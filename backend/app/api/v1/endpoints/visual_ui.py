"""Main-chat generated UI interactions. Authentication stays on the server."""

from typing import Annotated, Any

from fastapi import APIRouter, Depends, HTTPException, Query
from fastapi.responses import StreamingResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.chat_sse import SSE_HEADERS, chat_sse_stream, make_disconnect_push_callback
from app.core.security import get_current_user
from app.db.session import get_db
from app.schemas.visual_ui import UISubmission
from app.services.visual_ui import UIActionService, claim_follow_up_stream

router = APIRouter()


@router.get("/conversations/{conversation_id}/ui-actions")
async def ui_action_state(
    conversation_id: str,
    tool_call_id: Annotated[str, Query(min_length=1, max_length=100)],
    current_user: Annotated[dict[str, Any], Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> dict:
    return await UIActionService(db).state(conversation_id, current_user["email"], tool_call_id)


@router.post("/conversations/{conversation_id}/ui-actions")
async def submit_ui_action(
    conversation_id: str,
    data: UISubmission,
    current_user: Annotated[dict[str, Any], Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> dict:
    return await UIActionService(db, make_push_callback=make_disconnect_push_callback).submit(
        conversation_id, current_user["email"], data
    )


@router.post(
    "/conversations/{conversation_id}/ui-actions/follow-up/{message_id}/stream",
    response_class=StreamingResponse,
)
async def stream_ui_follow_up(
    conversation_id: str,
    message_id: str,
    current_user: Annotated[dict[str, Any], Depends(get_current_user)],
) -> StreamingResponse:
    stream = claim_follow_up_stream(conversation_id, current_user["email"], message_id)
    if stream is None:
        raise HTTPException(status_code=404, detail="Follow-up stream is no longer active")
    return StreamingResponse(
        chat_sse_stream(stream),
        media_type="text/event-stream",
        headers=SSE_HEADERS,
    )
