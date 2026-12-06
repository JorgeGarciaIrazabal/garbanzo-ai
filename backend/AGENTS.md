# Backend — Agent Context

Async FastAPI backend (SQLAlchemy/AsyncPG + PostgreSQL/pgvector, JWT auth).
This file is the package-local quick reference. Detailed reference is read on
demand: `../docs/architecture.md` (layout, flows, startup), `../docs/api.md`
(endpoint table), `../docs/database.md` (model notes), `../docs/environment.md`
(env vars).

## Commands (always via `just`, never `uv`/`pytest`/`uvicorn` directly)

- `just be-dev` — dev server, hot reload (port 8000)
- `just be-test` — pytest suite
- `just be-test tests/path/test_file.py::test_name` — focused pytest test
- `just be-upgrade pyjwt urllib3 virtualenv` — upgrade only named dependencies;
  without names, upgrades all. Exact synchronization removes unused packages
  left in `.venv`; audit the synchronized environment, not stale installations.
- `just be-lint` / `just be-format` — ruff check (including `PLC0415` top-level
  import enforcement) / ruff format
- `just be-lint-arch` — backend structural & repo hygiene invariants (import-free
  `__init__.py` namespaces, isolated `document_extract_worker` import closure,
  no eager `from app.db.session import async_session_maker`, layer boundaries,
  ratcheted 800-line module ceiling, migration numbering, `AGENTS.md`/`CLAUDE.md`
  symlink parity). Run via `just check` alongside Ruff and the FE linters.
  Intentional lazy imports carry `# noqa: PLC0415` with a rationale comment.
## Where code goes

- `app/api/v1/endpoints/*.py` — one router per resource, wired in `router.py`;
  shared detached SSE framing/headers live in `app/api/chat_sse.py`.
- `app/models/` — SQLAlchemy ORM. `app/schemas/` — Pydantic I/O.
- `app/services/` — business logic; endpoints stay thin.
- `app/topics/` — self-contained dynamic topic graph & GraphRAG context compiler
  (see `app/topics/AGENTS.md`).
- `app/core/` — `config.py` (pydantic-settings), `security.py` (JWT/bcrypt).

## Conventions

- Auth: depend on `get_current_user` (validates `Authorization: Bearer <token>`).
- Streaming: SSE chunks (`chunk`/`thinking`/`tool_call`/`tool_result`/`tool_execution`/`heartbeat`/`action_proposal`/`client_tool_request`/`topic_update`/`context_preparing`/`context_update`/`topic_drift`/`done`/`error`).
- Async everywhere: `AsyncSession`, `await` DB calls.
- New LLM provider: implement the `LLMProvider` ABC, register in `ProviderRegistry`.

## Migrations (no Alembic)

Add idempotent SQL to `migrations/NNN_description.sql`, always `ADD COLUMN IF NOT
EXISTS`. Applied once each at startup (`db/migrations.py`), tracked in
`schema_migrations`. A failing migration crashes startup by design.

## Gotchas

- `app.services` is an import-free namespace. Import classes from their owning
  modules; do not re-export them eagerly from the package initializer. Document
  workers must load parsers without database, conversation or provider modules.
- Startup creates current ORM tables before replaying historical migrations.
  Guard references to retired columns in old SQL when the current fresh schema
  no longer has them; test fresh startup and legacy upgrades in Docker.
- Work that must outlive the HTTP request (delegated workflows) is started with
  `asyncio.create_task` from the endpoint and **never awaited there** — awaiting
  re-couples it to the client's connection, which is the exact bug the feature
  exists to avoid. Such a task opens its own session via a *late* `from app.db
  import session as db_session` + `db_session.async_session_maker()` so tests
  pick up conftest's swapped maker (see the note above). Anything it needs to
  report goes to the DB (+ FCM), not the response.
- Chat SSE turns follow the same lifetime rule through `DetachedChatStream`:
  the model producer owns a fresh DB session and feeds the HTTP response via a
  queue, so cancelling the response consumer must never cancel generation.
  `ConversationTurnSink` captures the originating epoch once. Topic ingestion
  refreshes conversation state after each persisted message, so reading the
  conversation's live epoch for later tool/assistant messages can put a detached
  turn into a newer session. Native folder tools commit their announcement before
  storage mutations and rehydrate conversation state after a database rollback.
- Spawning opencode? Use `opencode_process.py` (setsid + `PR_SET_PDEATHSIG`,
  port picking, readiness probe) and `opencode_config.py` — shared by micro-apps
  and workflows, so the child-never-outlives-us guarantee holds in one place.
  Runtime OpenCode is pinned to 2.1.4 (`just opencode-install` /
  `just opencode-smoke`); V1 server endpoints are incompatible. V2 requires
  Basic auth, acknowledged `/api/event` subscription before `/prompt`, native
  events with `data`, and own inbox delivery before execution completion.
  Heartbeats are SSE comments. Project permissions retain their ordered denies;
  injected MCP tool policies cap the allowance independently of permissions.
- PEP 723 scripts such as `mcp_stdio_servers/web_search.py` get an isolated
  `uv` environment and do not inherit `backend/uv.lock`. Keep their dependency
  bounds aligned with the backend; the web-search server currently requires
  the MCP 1.x `FastMCP` API.
- Ollama thinking effort & GLM suppression: Ollama supports `think` values
  `off`, `low`, `medium`, `high`. For GLM models (`glm-5.2`, `glm-5.3`, etc.),
  sending `think: False` breaks Ollama's internal thinking parser and leaks raw
  `<think>...</think>` tokens into `content`. `OllamaProvider._resolve_think_kwarg`
  maps `off` on GLM models to `think="low"` with stream suppression. Streaming
  and persistence layers (`agent_turn.py`, `ChatMessageOut`) provide defense-in-depth
  tag stripping so reasoning traces never leak into message bodies.

- Micro-apps worktrees must stay in sync with `main` or the panel 404s.
  `MicroappWorkspaceManager.ensure_sync` rebases a *clean* worktree onto
  `origin/main` before starting the dev server (the orchestrator scans
  `apps/*` once at startup and never re-scans, so an app added to `main`
  after a worktree was created never appears — the dev-server's `pickApp()`
  returns null → `404 'not found'` in the panel). The periodic
  `microapps_sync_job` only runs when `MICROAPPS_GIT_URL` is set (prod); dev
  relies on the in-`ensure` rebase. "Clean" uses `git status -uno` so the
  gitignored `opencode.json` (seeded in every workspace) doesn't block it,
  but uncommitted tracked edits do (the user has work in flight —
  `publish`/`revert` resolve it interactively). When the app set changes on
  a rebase the dev server is restarted so the new app is registered.

- PostgreSQL runs only via Docker (`just docker-up-db`) — never a host instance.
- Startup ordering lives in `main.py` (`validate_topic_runtime_config` →
  `validate_decision_startup` → `init_db` → test user → admin promotion →
  template seed → style seed → fail stale workflow runs → TTS/STT background
  load → read-aloud cache init → scheduler → firebase).
- Tests run against an in-memory SQLite DB — never the real Postgres. conftest
  swaps `app.db.session.engine` and `async_session_maker` per test, so code
  paths that bypass `get_db` (`get_current_admin_user`, background jobs, etc.)
  also hit SQLite. Always import `from app.db import session as db_session` and
  call `db_session.async_session_maker()` rather than importing
  `async_session_maker` at module top level (`just be-lint-arch` enforces this).
  Async SQLite also requires local socket IPC for asyncio's thread wakeups.
  A session that denies socket sends cannot run these tests; the fixture exits
  with an explicit error before opening the DB instead of hanging.

- Ollama treats a system-only chat request as model loading (`done_reason=load`),
  yielding no generated text. Prompt-generation flows must include an explicit
  user turn after their system instructions.
