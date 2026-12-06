# Garbanzo AI — Backend

Async FastAPI backend (`SQLAlchemy` / `AsyncPG` + PostgreSQL / `pgvector`, JWT auth, SSE streaming, Ollama providers, in-process Kokoro TTS + Faster Whisper STT, Pocket read-aloud client, and OpenCode v2 workflow runtime).

## Development (always via root `justfile`)

Run commands from the repository root using `just` (never invoke `uv`, `uvicorn`, or `pytest` directly):

```bash
Copy/create backend/.env from backend/.env.example, then:

just be-install                                     # Sync backend/.venv (--extra dev)
just docker-up-db                                   # Start PostgreSQL (pgvector:pg16) in Docker
just be-dev                                         # FastAPI (:8000) + Pocket worker (:8021)
just be-test                                        # Full SQLite unit test suite
just be-test tests/test_auth_endpoints.py           # Focused pytest run
just be-lint && just be-lint-arch                   # Ruff (incl. PLC0415) + backend architecture gate
just ai-migration-smoke                             # Disposable Docker PostgreSQL migration smoke test
```

## Reference Documentation

- [`backend/AGENTS.md`](./AGENTS.md) — backend conventions, session/task lifetime rules, and gotchas
- [`backend/app/topics/AGENTS.md`](./app/topics/AGENTS.md) — dynamic topic graph and consolidation invariants
- [`../docs/architecture.md`](../docs/architecture.md) — backend layout, startup sequence, and streaming flows
- [`../docs/api.md`](../docs/api.md) — `/api/v1/*` and `/micro-apps/*` endpoint reference
- [`../docs/database.md`](../docs/database.md) — ORM models and idempotent `backend/migrations/NNN_*.sql` rules
- [`../docs/environment.md`](../docs/environment.md) — `backend/.env` settings reference
