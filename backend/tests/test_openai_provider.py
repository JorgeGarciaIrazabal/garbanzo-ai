"""Unit tests for OpenAIProvider and local OpenAI topic privacy checks."""

from __future__ import annotations

import json
from typing import Any

import httpx
import pytest

from app.core.config import Settings
from app.services.llm_provider import ChatOptions, Message
from app.services.openai_provider import (
    OpenAIProvider,
    _apply_thinking_fields,
    _build_response_format,
    _split_think_delta,
    _to_openai_messages,
)
from app.topics.topic_semantic_curator import TopicSemanticCurator


def _sse_bytes(events: list[dict[str, Any] | str]) -> bytes:
    lines: list[str] = []
    for ev in events:
        if isinstance(ev, str):
            lines.append(f"data: {ev}\n\n")
        else:
            lines.append(f"data: {json.dumps(ev)}\n\n")
    return "".join(lines).encode("utf-8")


def _make_provider(handler) -> OpenAIProvider:
    provider = OpenAIProvider(base_url="http://gufo-test:8090/v1", api_key="test-key")
    provider._client = httpx.AsyncClient(
        base_url=provider.base_url,
        headers=provider._headers(),
        transport=httpx.MockTransport(handler),
    )
    return provider


def test_to_openai_messages_matches_tool_call_ids_and_images():
    messages = [
        Message(role="system", content="Be helpful"),
        Message(role="user", content="Look at this", images=["iVBORw0KGgo="]),
        Message(
            role="assistant",
            content="",
            tool_calls=[
                {"id": "call_a", "name": "web_search", "arguments": {"query": "weather"}},
                {"name": "get_time", "arguments": {"tz": "UTC"}},
            ],
        ),
        Message(role="tool", content='{"temp": 22}'),
        Message(role="tool", content='{"time": "12:00"}'),
    ]
    wire = _to_openai_messages(messages)

    assert wire[1]["content"][0] == {"type": "text", "text": "Look at this"}
    assert wire[1]["content"][1]["image_url"]["url"].startswith("data:image/png;base64,")
    assert wire[2]["tool_calls"][0]["id"] == "call_a"
    assert json.loads(wire[2]["tool_calls"][0]["function"]["arguments"]) == {"query": "weather"}
    second_id = wire[2]["tool_calls"][1]["id"]
    assert wire[3] == {"role": "tool", "tool_call_id": "call_a", "content": '{"temp": 22}'}
    assert wire[4] == {"role": "tool", "tool_call_id": second_id, "content": '{"time": "12:00"}'}


def test_thinking_fields_and_response_format():
    payload: dict[str, Any] = {}
    _apply_thinking_fields(payload, "off")
    assert payload == {
        "reasoning_effort": "none",
        "chat_template_kwargs": {"enable_thinking": False},
    }

    payload_low: dict[str, Any] = {}
    _apply_thinking_fields(payload_low, "low")
    assert payload_low == {"reasoning_effort": "low"}

    assert _build_response_format("json") == {"type": "json_object"}
    schema = {"type": "object", "properties": {"ok": {"type": "boolean"}}}
    assert _build_response_format(schema) == {
        "type": "json_schema",
        "json_schema": {"name": "structured_output", "schema": schema},
    }


def test_split_think_delta_across_chunks():
    pieces, in_think = _split_think_delta("pre<think>plan ", False)
    assert pieces == [("pre", False), ("plan ", True)]
    assert in_think is True

    pieces, in_think = _split_think_delta("more</think>final", in_think)
    assert pieces == [("more", True), ("final", False)]
    assert in_think is False


@pytest.mark.asyncio
async def test_stream_chat_reasoning_content_and_chunked_tool_calls():
    captured_headers: dict[str, str] = {}

    def handler(request: httpx.Request) -> httpx.Response:
        if request.url.path == "/v1/models":
            return httpx.Response(
                200,
                json={
                    "data": [
                        {
                            "id": "qwen4-35b-a3b",
                            "owned_by": "gufo",
                            "context_length": 262144,
                            "architecture": {"input_modalities": ["text", "image"]},
                        }
                    ]
                },
            )
        captured_headers.update(dict(request.headers))
        body = _sse_bytes(
            [
                {"choices": [{"delta": {"reasoning_content": "Thinking step."}}]},
                {"choices": [{"delta": {"content": "Hello "}}]},
                {"choices": [{"delta": {"content": "world"}}]},
                {
                    "choices": [
                        {
                            "delta": {
                                "tool_calls": [
                                    {
                                        "index": 0,
                                        "id": "call_1",
                                        "function": {"name": "web_search", "arguments": '{"q":'},
                                    }
                                ]
                            }
                        }
                    ]
                },
                {
                    "choices": [
                        {
                            "delta": {
                                "tool_calls": [
                                    {
                                        "index": 0,
                                        "function": {"arguments": '"gufo"}'},
                                    }
                                ]
                            }
                        }
                    ]
                },
                {"choices": [], "usage": {"prompt_tokens": 120, "completion_tokens": 45}},
                "[DONE]",
            ]
        )
        return httpx.Response(200, content=body, headers={"content-type": "text/event-stream"})

    provider = _make_provider(handler)
    chunks = [
        c
        async for c in provider.stream_chat(
            [Message(role="user", content="Hi")],
            model="qwen4-35b-a3b",
            options=ChatOptions(think="low"),
        )
    ]
    await provider.close()

    assert captured_headers["authorization"] == "Bearer test-key"
    thinking_chunks = [c.content for c in chunks if c.is_thinking]
    text_chunks = [
        c.content for c in chunks if not c.is_thinking and not c.is_finished and c.content
    ]
    tool_chunks = [c.tool_calls for c in chunks if c.tool_calls]
    final = chunks[-1]

    assert "".join(thinking_chunks) == "Thinking step."
    assert "".join(text_chunks) == "Hello world"
    assert tool_chunks == [[{"id": "call_1", "name": "web_search", "arguments": {"q": "gufo"}}]]
    assert final.is_finished is True
    assert final.metadata["tokens_prompt"] == 120
    assert final.metadata["tokens_generated"] == 45
    assert final.metadata["thinking"] == "Thinking step."
    assert final.metadata["has_tool_calls"] is True


@pytest.mark.asyncio
async def test_stream_chat_rejects_images_when_model_lacks_vision():
    def handler(request: httpx.Request) -> httpx.Response:
        assert request.url.path == "/v1/models"
        return httpx.Response(
            200,
            json={
                "data": [
                    {
                        "id": "text-only",
                        "context_length": 32768,
                        "architecture": {"input_modalities": ["text"]},
                    }
                ]
            },
        )

    provider = _make_provider(handler)
    chunks = [
        c
        async for c in provider.stream_chat(
            [Message(role="user", content="describe", images=["iVBORw0KGgo="])],
            model="text-only",
        )
    ]
    await provider.close()

    assert len(chunks) == 1
    assert chunks[0].is_finished is True
    assert chunks[0].metadata["error_type"] == "unsupported_image_input"


@pytest.mark.asyncio
async def test_non_streaming_structured_chat_disables_thinking_by_default():
    captured_payloads: list[dict[str, Any]] = []

    def handler(request: httpx.Request) -> httpx.Response:
        captured_payloads.append(json.loads(request.content.decode("utf-8")))
        return httpx.Response(
            200,
            json={
                "choices": [
                    {"message": {"content": '{"should_respond": true, "reason": "direct"}'}}
                ]
            },
        )

    provider = _make_provider(handler)
    schema = {
        "type": "object",
        "properties": {"should_respond": {"type": "boolean"}, "reason": {"type": "string"}},
        "required": ["should_respond", "reason"],
    }
    answer = await provider.chat(
        [Message(role="user", content="Should I reply?")],
        model="qwen4-35b-a3b",
        options=ChatOptions(max_tokens=80, response_format=schema),
    )
    await provider.close()

    assert json.loads(answer) == {"should_respond": True, "reason": "direct"}
    assert captured_payloads[0]["reasoning_effort"] == "none"
    assert captured_payloads[0]["chat_template_kwargs"] == {"enable_thinking": False}
    assert captured_payloads[0]["response_format"]["type"] == "json_schema"


@pytest.mark.asyncio
async def test_list_models_and_health_check():
    def handler(request: httpx.Request) -> httpx.Response:
        assert request.url.path == "/v1/models"
        return httpx.Response(
            200,
            json={
                "data": [
                    {
                        "id": "qwen4-35b-a3b",
                        "owned_by": "gufo",
                        "context_length": 262144,
                        "architecture": {"input_modalities": ["text", "image"]},
                    }
                ]
            },
        )

    provider = _make_provider(handler)
    assert await provider.health_check() is True
    models = await provider.list_models()
    ctx = await provider.get_model_context_length("qwen4-35b-a3b")
    await provider.close()

    assert len(models) == 1
    assert models[0].id == "qwen4-35b-a3b"
    assert models[0].context_length == 262144
    assert models[0].supports_vision is True
    assert models[0].supports_tools is True
    assert ctx == 262144


def test_topic_privacy_allows_local_openai_and_blocks_remote_openai(monkeypatch):
    local_settings = Settings(
        _env_file=None,
        topic_context_privacy_mode="local_only",
        openai_base_url="http://host.docker.internal:8090/v1",
    )
    monkeypatch.setattr("app.topics.topic_semantic_curator.get_settings", lambda: local_settings)
    assert TopicSemanticCurator._privacy_allows_call("openai", "qwen4-35b-a3b") is True
    assert TopicSemanticCurator._privacy_allows_call("openai", "model:cloud") is False

    remote_settings = Settings(
        _env_file=None,
        topic_context_privacy_mode="local_only",
        openai_base_url="https://api.openai.com/v1",
    )
    monkeypatch.setattr("app.topics.topic_semantic_curator.get_settings", lambda: remote_settings)
    assert TopicSemanticCurator._privacy_allows_call("openai", "gpt-5") is False


@pytest.mark.asyncio
async def test_lora_model_alias_lists_and_injects_per_request_lora():
    captured_payloads: list[dict[str, Any]] = []

    def handler(request: httpx.Request) -> httpx.Response:
        if request.url.path == "/v1/models":
            return httpx.Response(
                200,
                json={
                    "data": [
                        {
                            "id": "qwen4-35b-a3b",
                            "owned_by": "gufo",
                            "context_length": 262144,
                            "architecture": {"input_modalities": ["text", "image"]},
                        }
                    ]
                },
            )
        captured_payloads.append(json.loads(request.content.decode("utf-8")))
        if captured_payloads[-1].get("stream"):
            body = _sse_bytes([{"choices": [{"delta": {"content": "ok"}}]}, "[DONE]"])
            return httpx.Response(200, content=body, headers={"content-type": "text/event-stream"})
        return httpx.Response(200, json={"choices": [{"message": {"content": "ok"}}]})

    provider = OpenAIProvider(
        base_url="http://gufo-test:8090/v1",
        lora_models={
            "qwen4-35b-a3b-uncensored": {
                "base_model": "qwen4-35b-a3b",
                "lora": [{"id": 0, "scale": 1.0}],
                "name": "Qwen4 35B A3B Uncensored",
                "description": "Heretic v3 LoRA",
            },
            "ghost-alias": {
                "base_model": "missing-model",
                "lora": [{"id": 1, "scale": 1.0}],
            },
        },
    )
    provider._client = httpx.AsyncClient(
        base_url=provider.base_url,
        headers=provider._headers(),
        transport=httpx.MockTransport(handler),
    )

    models = await provider.list_models()
    assert [m.id for m in models] == ["qwen4-35b-a3b", "qwen4-35b-a3b-uncensored"]
    alias = models[1]
    assert alias.name == "Qwen4 35B A3B Uncensored"
    assert alias.context_length == 262144
    assert alias.supports_vision is True
    assert await provider.get_model_context_length("qwen4-35b-a3b-uncensored") == 262144

    # Alias request rewrites model -> base_model and attaches per-request lora
    _ = [
        c
        async for c in provider.stream_chat(
            [Message(role="user", content="hi", images=["iVBORw0KGgo="])],
            model="qwen4-35b-a3b-uncensored",
        )
    ]
    # Stock request does not attach lora
    await provider.chat([Message(role="user", content="hi")], model="qwen4-35b-a3b")
    await provider.close()

    assert captured_payloads[0]["model"] == "qwen4-35b-a3b"
    assert captured_payloads[0]["lora"] == [{"id": 0, "scale": 1.0}]
    assert captured_payloads[1]["model"] == "qwen4-35b-a3b"
    assert "lora" not in captured_payloads[1]
