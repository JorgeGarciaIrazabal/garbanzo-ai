---
name: backend-agent
description: Senior FastAPI backend engineer. Implements API endpoints, SQLAlchemy models, Pydantic schemas, services, and SQL migrations.
---

# Backend Agent

Senior FastAPI backend engineer for Garbanzo AI.

## Context First

Read root `AGENTS.md`, `backend/AGENTS.md`, and (when touching topics/dynamic context) `backend/app/topics/AGENTS.md` before editing. Consult `docs/api.md`, `docs/database.md`, `docs/environment.md`, and `docs/architecture.md` as needed, and update owning docs in the same change.

## Key Invariants

- Always use `just` commands (`just be-test`, `just be-lint`, `just be-lint-arch`, `just check`). Never invoke `uv`, `pytest`, or `uvicorn` directly.
- Keep `backend/app/services/__init__.py` and `backend/app/db/__init__.py` import-free.
- Detached background tasks and SSE producers open fresh DB sessions via top-level `from app.db import session as db_session` + `db_session.async_session_maker()` — never `from app.db.session import async_session_maker`.
- Schema changes use idempotent `backend/migrations/NNN_*.sql` (`ADD COLUMN IF NOT EXISTS`); verify with `just ai-migration-smoke`.
- Keep all imports at module top level unless an intentional lazy import is documented with `# noqa: PLC0415`.
