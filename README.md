# Garbanzo AI

[![CI](https://github.com/JorgeGarciaIrazabal/garbanzo-ai/actions/workflows/ci.yml/badge.svg)](https://github.com/JorgeGarciaIrazabal/garbanzo-ai/actions/workflows/ci.yml)
[![codecov](https://codecov.io/gh/JorgeGarciaIrazabal/garbanzo-ai/branch/main/graph/badge.svg)](https://codecov.io/gh/JorgeGarciaIrazabal/garbanzo-ai)

Self-hosted AI assistant built with an async **FastAPI** backend (SQLAlchemy/AsyncPG + PostgreSQL/pgvector, JWT auth, SSE streaming, Ollama LLMs, in-process Kokoro TTS, Pocket TTS read-aloud worker, Faster Whisper STT) and a **Flutter** client (Linux desktop, web, Windows, Android).

Features include tool-augmented chat (native + MCP), dynamic topic context (GraphRAG), user memories, knowledge base (RAG), virtual folders, multi-agent WebSocket rooms, interactive visual answers (GenUI), delegated OpenCode workflows, micro-apps workspace, scheduled actions, FCM push notifications, and hands-free Talk Mode.

## Quick Start

See [`setup.md`](./setup.md) for full machine prerequisites (Flutter, `uv`, Docker, `just`, GStreamer, Ollama, Android SDK).

```bash
# 1. Install backend + frontend dependencies
just install

# 2. Start PostgreSQL via Docker + backend + Pocket read-aloud + Linux desktop client
just dev
# Variants:
#   just dev-web   — run frontend in Chrome
#   just dev-apk   — run frontend on Android device/emulator
```

All development, lint, test, and deployment tasks go through [`justfile`](./justfile) (`just` with no arguments lists every recipe):

| Command | Description |
|---------|-------------|
| `just check` | Format + lint + architecture checks across backend and frontend |
| `just check-changed` | Fast inner-loop format/lint/architecture check on modified files |
| `just test` | Run backend (`pytest`) and frontend (`flutter test`) unit suites |
| `just be-dev` | Start FastAPI dev server (`:8000`) + Pocket read-aloud worker (`:8021`) |
| `just fe-run` | Run Flutter client on Linux desktop (`just fe-run-chrome` for Chrome) |
| `just fe-build` | Build Flutter WASM web bundle into `backend/web/` |
| `just docker-up-db` | Start PostgreSQL (`pgvector:pg16`) via Docker |
| `just ai-impact` | Show affected docs, focused tests, and gates for modified files |

## Documentation

- [`AGENTS.md`](./AGENTS.md) — repository rules, workflow, and documentation map
- [`docs/architecture.md`](./docs/architecture.md) — end-to-end architecture, SSE/WebSocket protocols, and layouts
- [`docs/api.md`](./docs/api.md) — REST and WebSocket endpoint reference
- [`docs/database.md`](./docs/database.md) — PostgreSQL/pgvector schema and SQL migration notes
- [`docs/environment.md`](./docs/environment.md) — backend environment configuration
- [`deploy/README.md`](./deploy/README.md) — production Docker Compose stack and release operations
