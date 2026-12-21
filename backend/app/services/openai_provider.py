"""OpenAI-compatible LLM provider (Gufo, llama.cpp, vLLM, OpenAI, etc.)."""

from __future__ import annotations

import asyncio
import contextlib
import json
import logging
import traceback
import uuid
from collections import deque
from collections.abc import AsyncIterator
from typing import Any

import httpx

from app.services.llm_provider import ChatChunk, ChatOptions, LLMProvider, Message, ModelInfo

logger = logging.getLogger(__name__)

_TRANSIENT_ERRORS = (httpx.TransportError, ConnectionError)
_CONNECT_ATTEMPTS = 3
_RETRY_BACKOFF_SECONDS = 0.75

FIRST_CHUNK_TIMEOUT = 300.0
CHUNK_TIMEOUT = 120.0

_UNSUPPORTED_IMAGE_MESSAGE = (
    "This model cannot process image attachments. Switch to a model marked Vision and try again."
)


def _retry_delay(attempt: int) -> float:
    return _RETRY_BACKOFF_SECONDS * (2 ** (attempt - 1))


def _detect_image_mime(b64_data: str) -> str:
    if b64_data.startswith("iVBOR"):
        return "image/png"
    if b64_data.startswith("UklGR"):
        return "image/webp"
    if b64_data.startswith("R0lGOD"):
        return "image/gif"
    return "image/jpeg"


def _to_openai_messages(messages: list[Message]) -> list[dict[str, Any]]:
    """Convert internal Messages into OpenAI chat-completions wire format."""
    out: list[dict[str, Any]] = []
    pending_tool_ids: deque[str] = deque()
    call_counter = 0

    for msg in messages:
        if msg.role == "tool":
            call_counter += 1
            tool_call_id = (
                pending_tool_ids.popleft() if pending_tool_ids else f"call_{call_counter}"
            )
            out.append({"role": "tool", "tool_call_id": tool_call_id, "content": msg.content})
            continue

        if msg.role == "assistant" and msg.tool_calls:
            wire_calls: list[dict[str, Any]] = []
            for tc in msg.tool_calls:
                call_counter += 1
                tc_id = str(tc.get("id") or f"call_{call_counter}")
                pending_tool_ids.append(tc_id)
                raw_args = tc.get("arguments")
                if isinstance(raw_args, str):
                    args_str = raw_args
                else:
                    args_str = json.dumps(
                        raw_args if raw_args is not None else {}, ensure_ascii=False
                    )
                wire_calls.append(
                    {
                        "id": tc_id,
                        "type": "function",
                        "function": {"name": str(tc.get("name") or ""), "arguments": args_str},
                    }
                )
            out.append(
                {"role": "assistant", "content": msg.content or "", "tool_calls": wire_calls}
            )
            continue

        if msg.images:
            parts: list[dict[str, Any]] = []
            if msg.content:
                parts.append({"type": "text", "text": msg.content})
            for img in msg.images:
                url = (
                    img
                    if img.startswith(("data:", "http://", "https://"))
                    else (f"data:{_detect_image_mime(img)};base64,{img}")
                )
                parts.append({"type": "image_url", "image_url": {"url": url}})
            out.append({"role": msg.role, "content": parts})
            continue

        out.append({"role": msg.role, "content": msg.content})

    return out


def _apply_thinking_fields(payload: dict[str, Any], think: str | None) -> None:
    if think is None:
        return
    if think == "off":
        payload["reasoning_effort"] = "none"
        payload["chat_template_kwargs"] = {"enable_thinking": False}
    elif think in ("low", "medium", "high"):
        payload["reasoning_effort"] = think


def _split_think_delta(content: str, in_think_tag: bool) -> tuple[list[tuple[str, bool]], bool]:
    """Split a content chunk containing inline <think>...</think> tags.

    Returns ``([(text, is_thinking), ...], next_in_think_tag)``.
    """
    pieces: list[tuple[str, bool]] = []
    if in_think_tag:
        if "</think>" in content:
            think_part, answer_part = content.split("</think>", 1)
            in_think_tag = False
            clean_think = think_part.replace("<think>", "")
            if clean_think:
                pieces.append((clean_think, True))
            if answer_part:
                pieces.append((answer_part, False))
        else:
            clean_think = content.replace("<think>", "")
            if clean_think:
                pieces.append((clean_think, True))
        return pieces, in_think_tag

    if "<think>" in content:
        before_think, rest = content.split("<think>", 1)
        if before_think:
            pieces.append((before_think, False))
        if "</think>" in rest:
            think_part, answer_part = rest.split("</think>", 1)
            if think_part:
                pieces.append((think_part, True))
            if answer_part:
                pieces.append((answer_part, False))
        else:
            in_think_tag = True
            if rest:
                pieces.append((rest, True))
        return pieces, in_think_tag

    if "</think>" in content:
        think_part, answer_part = content.split("</think>", 1)
        if think_part:
            pieces.append((think_part, True))
        if answer_part:
            pieces.append((answer_part, False))
        return pieces, in_think_tag

    if content:
        pieces.append((content, False))
    return pieces, in_think_tag


def _build_response_format(response_format: dict[str, Any] | str | None) -> dict[str, Any] | None:
    if response_format is None:
        return None
    if isinstance(response_format, dict):
        return {
            "type": "json_schema",
            "json_schema": {
                "name": "structured_output",
                "schema": response_format,
            },
        }
    if response_format.strip().lower() == "json":
        return {"type": "json_object"}
    return None


def _parse_tool_arguments(raw: str) -> dict[str, Any]:
    if not raw.strip():
        return {}
    try:
        parsed = json.loads(raw)
    except json.JSONDecodeError:
        return {"_raw": raw}
    return parsed if isinstance(parsed, dict) else {"value": parsed}


def _is_unsupported_image_error(detail: str) -> bool:
    lowered = detail.lower()
    return (
        "vision" in lowered
        and ("not loaded" in lowered or "disabled" in lowered or "support" in lowered)
    ) or "does not support image" in lowered


class OpenAIProvider(LLMProvider):
    """OpenAI-compatible HTTP provider (Gufo, llama-server, vLLM, etc.)."""

    def __init__(
        self,
        base_url: str,
        api_key: str = "",
        lora_models: dict[str, dict[str, Any]] | None = None,
    ):
        self.base_url = base_url.rstrip("/")
        self._api_key = api_key
        self._lora_models: dict[str, dict[str, Any]] = dict(lora_models or {})
        self._client: httpx.AsyncClient | None = None
        self._model_meta: dict[str, tuple[int | None, bool]] = {}

    def _resolve_model(self, model: str) -> tuple[str, list[dict[str, Any]] | None]:
        spec = self._lora_models.get(model)
        if spec is None:
            return model, None
        return str(spec["base_model"]), list(spec["lora"])

    @property
    def name(self) -> str:
        return "openai"

    @property
    def supports_structured_output(self) -> bool:
        return True

    def _headers(self) -> dict[str, str]:
        headers = {"Content-Type": "application/json"}
        if self._api_key:
            headers["Authorization"] = f"Bearer {self._api_key}"
        return headers

    def _get_client(self) -> httpx.AsyncClient:
        if self._client is None:
            self._client = httpx.AsyncClient(
                base_url=self.base_url,
                headers=self._headers(),
                timeout=httpx.Timeout(
                    connect=30.0, read=FIRST_CHUNK_TIMEOUT, write=60.0, pool=30.0
                ),
            )
        return self._client

    async def _refresh_model_meta(self) -> list[dict[str, Any]]:
        resp = await self._get_client().get("/models", timeout=15.0)
        resp.raise_for_status()
        payload = resp.json()
        entries = payload.get("data") if isinstance(payload, dict) else []
        if not isinstance(entries, list):
            return []
        for entry in entries:
            if not isinstance(entry, dict):
                continue
            model_id = entry.get("id")
            if not isinstance(model_id, str) or not model_id:
                continue
            ctx: int | None = None
            raw_ctx = entry.get("context_length") or entry.get("max_model_len")
            if raw_ctx is not None:
                with contextlib.suppress(TypeError, ValueError):
                    ctx = int(raw_ctx)
            arch = entry.get("architecture")
            modalities = arch.get("input_modalities") if isinstance(arch, dict) else None
            has_vision = isinstance(modalities, list) and any(
                isinstance(m, str) and m.lower() == "image" for m in modalities
            )
            self._model_meta[model_id] = (ctx, has_vision)
        return entries

    async def _get_model_meta(self, model: str) -> tuple[int | None, bool] | None:
        resolved, _ = self._resolve_model(model)
        cached = self._model_meta.get(resolved)
        if cached is not None:
            return cached
        try:
            await self._refresh_model_meta()
        except Exception as e:
            logger.warning(
                "Failed to fetch OpenAI-compatible model metadata for %s: %s", resolved, e
            )
            return None
        return self._model_meta.get(resolved)

    async def get_model_context_length(self, model: str) -> int | None:
        meta = await self._get_model_meta(model)
        return meta[0] if meta is not None else None

    async def get_model_supports_tools(self, model: str) -> bool | None:
        return True

    def _build_payload(
        self,
        messages: list[Message],
        model: str,
        opts: ChatOptions,
        *,
        stream: bool,
        tools: list[dict[str, Any]] | None = None,
    ) -> dict[str, Any]:
        wire_model, lora = self._resolve_model(model)
        payload: dict[str, Any] = {
            "model": wire_model,
            "messages": _to_openai_messages(messages),
            "stream": stream,
            "temperature": opts.temperature,
        }
        if lora:
            payload["lora"] = lora
        if stream:
            payload["stream_options"] = {"include_usage": True}
        if opts.max_tokens is not None:
            payload["max_tokens"] = opts.max_tokens
        if opts.top_p is not None:
            payload["top_p"] = opts.top_p
        if tools:
            payload["tools"] = tools
        resp_fmt = _build_response_format(opts.response_format)
        if resp_fmt is not None:
            payload["response_format"] = resp_fmt
        # For non-streaming structured-output or tiny-budget calls (auto-judge,
        # titles, memory extraction), disable thinking unless the caller asked
        # for a specific effort so reasoning tokens don't truncate the output.
        effective_think = opts.think
        if (
            effective_think is None
            and not stream
            and (resp_fmt is not None or (opts.max_tokens is not None and opts.max_tokens <= 256))
        ):
            effective_think = "off"
        _apply_thinking_fields(payload, effective_think)
        return payload

    async def _stream_sse_events(self, payload: dict[str, Any]) -> AsyncIterator[dict[str, Any]]:
        """Open SSE stream with retry on transient/5xx failures before first event."""
        client = self._get_client()
        for attempt in range(1, _CONNECT_ATTEMPTS + 1):
            try:
                async with client.stream("POST", "/chat/completions", json=payload) as response:
                    if response.status_code >= 500 and attempt < _CONNECT_ATTEMPTS:
                        await response.aread()
                        delay = _retry_delay(attempt)
                        logger.warning(
                            "OpenAI backend HTTP %d (attempt %d/%d) — retrying in %.1fs",
                            response.status_code,
                            attempt,
                            _CONNECT_ATTEMPTS,
                            delay,
                        )
                        await asyncio.sleep(delay)
                        continue
                    if response.status_code >= 400:
                        body = (await response.aread()).decode("utf-8", errors="replace")
                        raise httpx.HTTPStatusError(
                            f"HTTP {response.status_code}: {body[:400]}",
                            request=response.request,
                            response=response,
                        )
                    line_iter = response.aiter_lines().__aiter__()
                    first_event = True
                    while True:
                        timeout = FIRST_CHUNK_TIMEOUT if first_event else CHUNK_TIMEOUT
                        try:
                            raw_line = await asyncio.wait_for(
                                line_iter.__anext__(), timeout=timeout
                            )
                        except StopAsyncIteration:
                            return
                        line = raw_line.strip()
                        if not line or line.startswith(":") or not line.startswith("data:"):
                            continue
                        data_str = line[5:].strip()
                        if data_str == "[DONE]":
                            return
                        try:
                            event = json.loads(data_str)
                        except json.JSONDecodeError:
                            continue
                        if isinstance(event, dict):
                            first_event = False
                            yield event
                    return
            except _TRANSIENT_ERRORS as e:
                if attempt == _CONNECT_ATTEMPTS:
                    raise
                delay = _retry_delay(attempt)
                logger.warning(
                    "OpenAI backend connection failed (attempt %d/%d): %s — retrying in %.1fs",
                    attempt,
                    _CONNECT_ATTEMPTS,
                    e,
                    delay,
                )
                await asyncio.sleep(delay)

    async def stream_chat(
        self,
        messages: list[Message],
        model: str,
        options: ChatOptions | None = None,
        cancel_event: asyncio.Event | None = None,
        tools: list[dict[str, Any]] | None = None,
    ) -> AsyncIterator[ChatChunk]:
        opts = options or ChatOptions()
        meta = await self._get_model_meta(model)
        if any(m.images for m in messages) and meta is not None and not meta[1]:
            yield ChatChunk(
                content=_UNSUPPORTED_IMAGE_MESSAGE,
                is_finished=True,
                metadata={
                    "error": True,
                    "error_type": "unsupported_image_input",
                    "status_code": 400,
                    "auto_report": False,
                },
            )
            return

        payload = self._build_payload(messages, model, opts, stream=True, tools=tools)
        accumulated_thinking = ""
        tool_call_buffers: dict[int, dict[str, str]] = {}
        usage: dict[str, Any] = {}
        in_think_tag = False

        try:
            async for event in self._stream_sse_events(payload):
                if cancel_event and cancel_event.is_set():
                    yield ChatChunk(content="", is_finished=True, metadata={"cancelled": True})
                    return

                ev_usage = event.get("usage")
                if isinstance(ev_usage, dict):
                    usage = ev_usage

                choices = event.get("choices") or []
                if not choices or not isinstance(choices[0], dict):
                    continue
                delta = choices[0].get("delta") or {}
                if not isinstance(delta, dict):
                    continue

                reasoning = delta.get("reasoning_content") or delta.get("reasoning") or ""
                if isinstance(reasoning, str) and reasoning:
                    accumulated_thinking += reasoning
                    yield ChatChunk(content=reasoning, is_finished=False, is_thinking=True)

                content = delta.get("content") or ""
                if isinstance(content, str) and content:
                    pieces, in_think_tag = _split_think_delta(content, in_think_tag)
                    for piece, is_thinking in pieces:
                        if is_thinking:
                            accumulated_thinking += piece
                        yield ChatChunk(content=piece, is_finished=False, is_thinking=is_thinking)

                delta_tool_calls = delta.get("tool_calls") or []
                if isinstance(delta_tool_calls, list):
                    for pos, tc in enumerate(delta_tool_calls):
                        if not isinstance(tc, dict):
                            continue
                        idx = tc.get("index")
                        slot = int(idx) if isinstance(idx, int) else pos
                        buf = tool_call_buffers.setdefault(
                            slot, {"id": "", "name": "", "arguments": ""}
                        )
                        if tc.get("id"):
                            buf["id"] = str(tc["id"])
                        func = tc.get("function")
                        if isinstance(func, dict):
                            if func.get("name"):
                                buf["name"] += str(func["name"])
                            if func.get("arguments"):
                                buf["arguments"] += str(func["arguments"])

            accumulated_tool_calls = [
                {
                    "id": buf["id"] or str(uuid.uuid4()),
                    "name": buf["name"],
                    "arguments": _parse_tool_arguments(buf["arguments"]),
                }
                for _, buf in sorted(tool_call_buffers.items())
                if buf["name"]
            ]
            if accumulated_tool_calls:
                yield ChatChunk(content="", is_finished=False, tool_calls=accumulated_tool_calls)

            metadata: dict[str, Any] = {}
            if isinstance(usage.get("completion_tokens"), int):
                metadata["tokens_generated"] = usage["completion_tokens"]
            if isinstance(usage.get("prompt_tokens"), int):
                metadata["tokens_prompt"] = usage["prompt_tokens"]
            if accumulated_thinking:
                metadata["thinking"] = accumulated_thinking
            if accumulated_tool_calls:
                metadata["has_tool_calls"] = True
            yield ChatChunk(content="", is_finished=True, metadata=metadata)
        except httpx.HTTPStatusError as e:
            detail = str(e)
            logger.error("OpenAI backend HTTP error: %s", detail)
            if _is_unsupported_image_error(detail):
                yield ChatChunk(
                    content=_UNSUPPORTED_IMAGE_MESSAGE,
                    is_finished=True,
                    metadata={
                        "error": True,
                        "error_type": "unsupported_image_input",
                        "status_code": e.response.status_code,
                        "auto_report": False,
                    },
                )
                return
            status = e.response.status_code
            content = (
                "The model backend failed repeatedly. Please try again in a minute, or switch to a different model."
                if status >= 500
                else f"Model backend error: {detail}"
            )
            yield ChatChunk(
                content=content,
                is_finished=True,
                metadata={
                    "error": True,
                    "status_code": status,
                    "model": model,
                    "stack_trace": traceback.format_exc(),
                },
            )
        except TimeoutError:
            logger.error("OpenAI backend stream timed out for model %s", model)
            yield ChatChunk(
                content="Model backend stopped responding mid-stream (timeout).",
                is_finished=True,
                metadata={
                    "error": True,
                    "error_type": "stream_timeout",
                    "stack_trace": traceback.format_exc(),
                },
            )
        except _TRANSIENT_ERRORS as e:
            logger.error("OpenAI backend connection error after retries: %s", e)
            yield ChatChunk(
                content=f"Failed to connect to model backend: {e}",
                is_finished=True,
                metadata={"error": True, "stack_trace": traceback.format_exc()},
            )
        except Exception as e:
            logger.exception("Unexpected error in OpenAI-compatible streaming")
            yield ChatChunk(
                content=f"Unexpected error: {e}",
                is_finished=True,
                metadata={"error": True, "stack_trace": traceback.format_exc()},
            )

    async def chat(
        self,
        messages: list[Message],
        model: str,
        options: ChatOptions | None = None,
        tools: list[dict[str, Any]] | None = None,
    ) -> str:
        opts = options or ChatOptions()
        payload = self._build_payload(messages, model, opts, stream=False, tools=tools)
        client = self._get_client()
        response: httpx.Response | None = None
        for attempt in range(1, _CONNECT_ATTEMPTS + 1):
            try:
                response = await client.post("/chat/completions", json=payload)
                if response.status_code >= 500 and attempt < _CONNECT_ATTEMPTS:
                    delay = _retry_delay(attempt)
                    logger.warning(
                        "OpenAI chat HTTP %d (attempt %d/%d) — retrying in %.1fs",
                        response.status_code,
                        attempt,
                        _CONNECT_ATTEMPTS,
                        delay,
                    )
                    await asyncio.sleep(delay)
                    continue
                response.raise_for_status()
                break
            except _TRANSIENT_ERRORS as e:
                if attempt == _CONNECT_ATTEMPTS:
                    raise
                delay = _retry_delay(attempt)
                logger.warning(
                    "OpenAI chat connection failed (attempt %d/%d): %s — retrying in %.1fs",
                    attempt,
                    _CONNECT_ATTEMPTS,
                    e,
                    delay,
                )
                await asyncio.sleep(delay)
        if response is None:
            raise RuntimeError("OpenAI-compatible chat request did not return a response")
        data = response.json()
        choices = data.get("choices") or []
        message = choices[0].get("message") if choices and isinstance(choices[0], dict) else {}
        content = (message.get("content") or "") if isinstance(message, dict) else ""
        if "</think>" in content:
            content = content.split("</think>", 1)[1].strip()
        return content

    async def list_models(self) -> list[ModelInfo]:
        try:
            entries = await self._refresh_model_meta()
        except Exception as e:
            logger.error("Failed to list OpenAI-compatible models: %s", e)
            return []
        models: list[ModelInfo] = []
        for entry in entries:
            if not isinstance(entry, dict):
                continue
            model_id = entry.get("id")
            if not isinstance(model_id, str) or not model_id:
                continue
            ctx, has_vision = self._model_meta.get(model_id, (None, False))
            owner = entry.get("owned_by")
            display_name = model_id.replace("-", " ").title()
            description = (
                f"Local {owner}" if isinstance(owner, str) and owner else "OpenAI-compatible"
            )
            models.append(
                ModelInfo(
                    id=model_id,
                    name=display_name,
                    description=description,
                    context_length=ctx,
                    supports_tools=True,
                    supports_vision=has_vision,
                    supports_thinking=True,
                    thinking_levels=["off", "low", "medium", "high"],
                    default_thinking_level="low",
                )
            )
        seen_ids = {m.id for m in models}
        for alias_id, spec in self._lora_models.items():
            if alias_id in seen_ids:
                continue
            base_model = str(spec["base_model"])
            if base_model not in self._model_meta:
                continue
            ctx, has_vision = self._model_meta[base_model]
            models.append(
                ModelInfo(
                    id=alias_id,
                    name=spec.get("name") or alias_id.replace("-", " ").title(),
                    description=spec.get("description") or f"Local LoRA on {base_model}",
                    context_length=ctx,
                    supports_tools=True,
                    supports_vision=has_vision,
                    supports_thinking=True,
                    thinking_levels=["off", "low", "medium", "high"],
                    default_thinking_level="low",
                )
            )
        return models

    async def health_check(self) -> bool:
        try:
            resp = await self._get_client().get("/models", timeout=10.0)
            return resp.status_code == 200
        except Exception:
            return False

    async def close(self) -> None:
        if self._client is not None:
            await self._client.aclose()
            self._client = None
