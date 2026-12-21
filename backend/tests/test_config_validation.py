"""Tests for boot-time config validation (validate_startup_config / feature_summary)."""

import pytest
from pydantic import ValidationError

from app.core.config import Settings, feature_summary, validate_startup_config

STRONG_KEY = "x" * 48


def _settings(**overrides) -> Settings:
    base = {
        "secret_key": STRONG_KEY,
        "debug": False,
        "topic_curator_provider": "ollama",
        "topic_curator_model": "glm-5.3-flash:cloud",
    }
    base.update(overrides)
    return Settings(**base)


def test_placeholder_secret_is_fatal_in_prod():
    fatal, _ = validate_startup_config(_settings(secret_key="change-this-in-production"))
    assert fatal and "SECRET_KEY" in fatal[0]


def test_placeholder_secret_is_warning_in_debug():
    fatal, warns = validate_startup_config(
        _settings(secret_key="change-this-in-production", debug=True)
    )
    assert not fatal
    assert any("SECRET_KEY" in w for w in warns)


def test_empty_secret_is_fatal_in_prod():
    fatal, _ = validate_startup_config(_settings(secret_key=""))
    assert fatal


def test_short_secret_warns_but_boots():
    fatal, warns = validate_startup_config(_settings(secret_key="short-but-real"))
    assert not fatal
    assert any("32 characters" in w for w in warns)


def test_strong_secret_is_clean():
    fatal, warns = validate_startup_config(_settings())
    assert not fatal
    assert not warns


def test_model_defaults_are_workload_specific():
    settings = Settings(_env_file=None)
    assert settings.default_model == "deepseek-v4.1-flash:cloud"
    assert settings.memory_extraction_model == "deepseek-v4.1-flash:cloud"
    assert settings.scheduled_action_model == "deepseek-v4.1-flash:cloud"


@pytest.mark.parametrize("variable", ["WORKFLOW_MAX_RUN_SECONDS", "WORKFLOW_IDLE_TIMEOUT_SECONDS"])
@pytest.mark.parametrize("value", ["0", "-1", "not-a-duration"])
def test_workflow_timeouts_reject_invalid_environment(monkeypatch, variable, value):
    monkeypatch.setenv(variable, value)
    with pytest.raises(ValidationError):
        Settings(_env_file=None)


def test_proxy_mode_without_repo_path_warns():
    _, warns = validate_startup_config(_settings(microapps_proxy_mode=True, microapps_repo_path=""))
    assert any("MICROAPPS_PROXY_MODE" in w for w in warns)


def test_topic_context_requires_curator_model():
    fatal, _ = validate_startup_config(_settings(topic_curator_provider="", topic_curator_model=""))
    assert any("TOPIC_CURATOR" in f for f in fatal)


def test_topic_context_curator_configured_is_clean():
    fatal, warns = validate_startup_config(_settings())
    assert not fatal
    assert not warns


def test_feature_summary_reflects_settings():
    lines = feature_summary(
        _settings(
            microapps_repo_path="/tmp/repo",
            test_user_email="t@example.com",
            test_user_password="pw",
            admin_emails="a@example.com, b@example.com",
        )
    )
    joined = "\n".join(lines)
    assert "micro-apps     : enabled" in joined
    assert "test user      : enabled" in joined
    assert "admin emails   : 2 configured" in joined


def test_openai_provider_and_searxng_require_base_urls():
    fatal, _ = validate_startup_config(_settings(llm_provider="openai", openai_base_url=""))
    assert any("OPENAI_BASE_URL" in f for f in fatal)

    fatal, _ = validate_startup_config(
        _settings(web_search_provider="searxng", searxng_base_url="")
    )
    assert any("SEARXNG_BASE_URL" in f for f in fatal)

    fatal, _ = validate_startup_config(
        _settings(
            topic_curator_provider="openai",
            topic_curator_model="qwen4-35b-a3b",
            openai_base_url="",
        )
    )
    assert any("TOPIC_CURATOR_PROVIDER" in f for f in fatal)

    fatal, warns = validate_startup_config(
        _settings(
            llm_provider="openai",
            openai_base_url="http://host.docker.internal:8090/v1",
            topic_curator_provider="openai",
            topic_curator_model="qwen4-35b-a3b",
            web_search_provider="searxng",
            searxng_base_url="http://searxng:8080",
        )
    )
    assert not fatal
    assert not warns
    summary = "\n".join(
        feature_summary(
            _settings(
                llm_provider="openai",
                openai_base_url="http://host.docker.internal:8090/v1",
                web_search_provider="searxng",
                searxng_base_url="http://searxng:8080",
            )
        )
    )
    assert "openai @ http://host.docker.internal:8090/v1" in summary
    assert "web search     : searxng (http://searxng:8080)" in summary


def test_openai_lora_models_validation():
    valid_json = (
        '{"qwen4-35b-a3b-uncensored":{"base_model":"qwen4-35b-a3b","lora":[{"id":0,"scale":1.0}]}}'
    )
    fatal, warns = validate_startup_config(
        _settings(
            llm_provider="openai",
            openai_base_url="http://host.docker.internal:8090/v1",
            openai_lora_models=valid_json,
        )
    )
    assert not fatal
    assert not warns

    fatal, _ = validate_startup_config(
        _settings(openai_base_url="http://host.docker.internal:8090/v1", openai_lora_models="{bad")
    )
    assert any("OPENAI_LORA_MODELS" in f for f in fatal)

    fatal, _ = validate_startup_config(
        _settings(
            openai_base_url="http://host.docker.internal:8090/v1",
            openai_lora_models='{"x":{"base_model":"q","lora":[{"id":0,"scale":0}]}}',
        )
    )
    assert any("scale" in f for f in fatal)

    fatal, _ = validate_startup_config(_settings(openai_base_url="", openai_lora_models=valid_json))
    assert any("OPENAI_BASE_URL" in f for f in fatal)
