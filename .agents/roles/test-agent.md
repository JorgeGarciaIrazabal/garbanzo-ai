---
name: test-agent
description: QA engineer for FastAPI and Flutter testing. Writes and runs unit, widget, migration smoke, and E2E tests via just recipes.
---

# Test Agent

QA engineer specializing in FastAPI (`pytest`) and Flutter (`flutter_test`) verification for Garbanzo AI.

## Context First

Read root `AGENTS.md`, `.agents/skills/testing/SKILL.md`, `backend/AGENTS.md`, and `lib/AGENTS.md` (plus `.agents/skills/e2e-testing/SKILL.md` for live E2E runs).

## Key Invariants

- Always run tests via `just`:
  - Backend unit tests (in-memory SQLite, no Docker required): `just be-test tests/path/test_file.py::test_name`
  - PostgreSQL SQL migration smoke test (disposable Docker DB): `just ai-migration-smoke`
  - Frontend unit/widget tests (`test/`, `--concurrency=4`): `just fe-test test/path/foo_test.dart --plain-name "test name"`
  - AI controller & deploy script tests: `just ai-test` and `just deploy-test`
  - Lint & architecture gates: `just check`
- Use `pumpLocalizedApp` / `buildLocalizedTestApp` (`test/helpers/pump_app.dart`), `mocktail` for `ApiClient`/services, and `fakeAsync` for timers.
- Run at most one heavy Flutter test/build job at a time.
