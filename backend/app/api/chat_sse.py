"""Shared Server-Sent Events headers, chat stream framing, and disconnect push."""

from __future__ import annotations

import asyncio
import logging
from collections.abc import AsyncIterator, Awaitable, Callable
from datetime import UTC, datetime
from typing import Any

from app.db import session as db_session
from app.schemas.chat import ChatResponseChunk
from app.services import fcm_service
from app.services.conversation_service import ConversationService
from app.services.detached_chat_stream import DetachedChatStream
from app.services.mute_util import is_muted

logger = logging.getLogger(__name__)

SSE_HEADERS: dict[str, str] = {
    "Cache-Control": "no-cache",
    "Connection": "keep-alive",
    "X-Accel-Buffering": "no",
}


async def chat_sse_stream(
    chunks: AsyncIterator[Any],
    *,
    on_client_disconnect: Callable[[str], Awaitable[None]] | None = None,
) -> AsyncIterator[str]:
    """Serialize provider chunks into SSE ``data: ...\\n\\n`` frames.

    If the client disconnects mid-stream (yield raises ``CancelledError``), a
    ``DetachedChatStream`` is only marked disconnected; its producer keeps
    running and owns the eventual completion notification. Plain iterators use
    ``on_client_disconnect`` immediately with content accumulated so far.
    """
    accumulated = ""
    try:
        async for chunk in chunks:
            if (
                chunk.content
                and not chunk.is_finished
                and not chunk.is_thinking
                and not chunk.tool_calls
                and not (chunk.metadata and chunk.metadata.get("error"))
            ):
                accumulated += chunk.content

            if chunk.metadata and chunk.metadata.get("error"):
                # Checked BEFORE is_finished: error chunks also carry
                # is_finished=True, and serializing them as a bare `done`
                # would silently swallow the failure (the client ignores
                # done chunks with no accumulated content).
                response = ChatResponseChunk(
                    type="error",
                    error=chunk.content,
                    metadata=chunk.metadata,
                )
            elif chunk.metadata and any(
                event_type in chunk.metadata
                for event_type in ("topic_update", "context_preparing", "context_update")
            ):
                event_type = next(
                    event_type
                    for event_type in ("topic_update", "context_preparing", "context_update")
                    if event_type in chunk.metadata
                )
                response = ChatResponseChunk(
                    type=event_type,
                    content="",
                    metadata={event_type: chunk.metadata[event_type]},
                )
            elif chunk.is_finished:
                response = ChatResponseChunk(type="done", metadata=chunk.metadata)
            elif chunk.tool_calls:
                response = ChatResponseChunk(
                    type="tool_call",
                    tool_calls=chunk.tool_calls,
                )
            elif chunk.metadata and chunk.metadata.get("tool_result"):
                response = ChatResponseChunk(
                    type="tool_result",
                    tool_result=chunk.metadata["tool_result"],
                )
            elif chunk.metadata and chunk.metadata.get("tool_execution"):
                response = ChatResponseChunk(
                    type="tool_execution",
                    metadata=chunk.metadata,
                )
            elif chunk.metadata and chunk.metadata.get("action_proposal"):
                response = ChatResponseChunk(
                    type="action_proposal",
                    metadata=chunk.metadata,
                )
            elif chunk.metadata and chunk.metadata.get("client_tool_request"):
                response = ChatResponseChunk(
                    type="client_tool_request",
                    metadata=chunk.metadata,
                )
            elif chunk.metadata and chunk.metadata.get("heartbeat"):
                response = ChatResponseChunk(
                    type="heartbeat",
                    metadata=chunk.metadata,
                )
            elif chunk.is_thinking:
                response = ChatResponseChunk(type="thinking", content=chunk.content)
            else:
                response = ChatResponseChunk(type="chunk", content=chunk.content)

            yield f"data: {response.model_dump_json()}\n\n"
    except asyncio.CancelledError:
        if isinstance(chunks, DetachedChatStream):
            chunks.mark_disconnected()
        elif on_client_disconnect is not None:
            asyncio.create_task(on_client_disconnect(accumulated))
        raise
    except Exception as e:
        error_response = ChatResponseChunk(
            type="error",
            error=str(e),
            metadata={"error": True},
        )
        yield f"data: {error_response.model_dump_json()}\n\n"


def make_disconnect_push_callback(
    user_id: str, conversation_id: str
) -> Callable[[str], Awaitable[None]]:
    """Build a callback that sends an FCM push with the accumulated response."""

    async def _push(accumulated: str) -> None:
        if not accumulated.strip():
            return
        try:
            body = accumulated.strip()
            if len(body) > 160:
                body = body[:157] + "..."

            async with db_session.async_session_maker() as session:
                conversation = await ConversationService(session).get(
                    conversation_id, user_id, include_messages=False
                )
                if conversation is not None and is_muted(
                    conversation.muted_until, datetime.now(UTC)
                ):
                    return
                await fcm_service.send_to_user(
                    session,
                    user_id,
                    title="Response ready",
                    body=body,
                    channel="chat_responses",
                    data={"conversation_id": conversation_id},
                )
        except Exception:
            logger.exception("Failed to send push notification on disconnect")

    return _push
