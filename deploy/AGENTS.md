# Deploy — Agent Context

Self-contained production Docker Compose stack (project `garbanzo-prod`), fully
isolated from dev: its own PostgreSQL, volumes, and network. `README.md` here is
the human ops guide (first-time setup, rollback, psql, data recovery) — consult
it for procedures. This file is the agent quick reference.

## Commands (from repo root, via `just`)

- `just deploy` — ship local `main`: web build → backend image → stack → health → signed APK + GitHub Release
- `just deploy-model <model>` — pull one model into the production Ollama volume
- `just deploy-status` — compose ps + local & enabled public health checks
- `just deploy-tunnel-up cloudflared` — start the Cloudflare connector beside ngrok
- `just deploy-tunnel-apply` — apply both CORS origins to backend, recreating it
- `just deploy-logs [backend|postgres|ollama|read-aloud|ngrok|cloudflared]` — tail prod logs
- `just deploy-restart` — restart services (keeps data); `just deploy-down` — stop (keeps volumes)

## Routine release execution

Follow [the releases skill](../.agents/skills/releases/SKILL.md) sequentially.
`just deploy` owns the exact-source full tests, builds, health checks, APK
publication and initial evidence; reuse its results. Add only required focused
behavior checks, watch desktop CI once, confirm assets once and finalize the
existing evidence once. Keep polling and log processing in code with compact
output; expand investigation only for failures or explicit acceptance criteria.

## Layout

- `docker-compose.yml` — services: **postgres** (pgvector), **backend** (image
  built by `just deploy`, `127.0.0.1:8001`), **read-aloud** (private Pocket int8
  TTS worker on `:8021`, 6 GiB limit), **ollama** (containerized, own
  volume), **ngrok** and **cloudflared** (selectable public connectors to `backend:8000`).
- `scripts/prod-config.sh` selects ngrok, Cloudflare, or both and validates the primary URL.
  `PUBLIC_APP_URL` is baked into release builds; both enabled origins enter CORS.
- `docker-compose.gpu.yml` — optional backend GPU access; `just deploy` adds it
  and builds the shared CUDA 12.6 image when either voice device is `cuda`.
- `.env` (gitignored) — all prod secrets. `.env.example` documents the keys.
- Android release signing is local-only: `just deploy-android-signing-setup`
  creates the permanent keystore outside the repo and records its credentials
  in `deploy/.env`. Release builds fail instead of falling back to a debug key.

## Deploy side effects

- `just deploy` builds from a snapshot of **local `main`** (works from any
  branch with a dirty tree), then generates a changelog section into
  `CHANGELOG.md`, bumps the patch version in `pubspec.yaml`, commits both on
  `main`, tags `v<version>` (tag message carries `API_URL: <PUBLIC_APP_URL>`
  plus the changelog section), and **pushes both to `origin`**.
- The changelog is **LLM-authored**: `scripts/deploy.sh` feeds sanitized commit
  subjects and exact Report-ID/task associations to Codex with
  `scripts/changelog-instructions.md`, and the controller prepends a section to
  `CHANGELOG.md` (User requests completed / Features / Fixes). Raw report
  diagnostics are not sent to the model. If generation fails, a deterministic
  sanitized commit summary is used. See the releases skill for evidence rules.
- The deploy host creates the GitHub Release and attaches its locally signed
  `garbanzo-ai-android-<version>.apk`; the Android signing key never leaves the
  host. The pushed `v*` tag triggers `.github/workflows/build-desktop-apps.yml`:
  Linux `.tar.gz` + Windows `.zip` baked with `--dart-define=API_BASE_URL`
  from the tag annotation, appended to that release. No APK/Firebase/signing
  credentials enter CI.
- Native auto-updaters consume those same GitHub Releases: the backend
  proxies `releases/latest` at `GET /api/v1/version/latest` (repo from
  `GITHUB_REPO`), and the image gets the release version baked in via the
  `APP_VERSION` build arg so `/api/v1/health` reports it.

## Gotchas

- Never commit `.env`; edit `.env.example` when adding a key.
- If deployment reports a busy writer lock, inspect its holder with `lslocks`.
  An orphaned `adb` server can retain the descriptor from an earlier deploy.
  Confirm no deployment is running, then restart that identified local server
  before retrying. Never remove the lock file to bypass an active writer.
- Never replace or lose the Android release keystore: installed APKs accept
  updates only from the same signing key. Keep an encrypted off-machine backup.
- `gh` must be authenticated on the deploy host with release write access;
  deploy preflight checks it before shipping anything.
- No secrets in the image — web is baked in, everything else comes from env.
- Migrations auto-apply at backend startup; on first deploy the `ollama` volume is
  empty, so pull the app's models into the container (see `README.md`).
- `MICROAPPS_PROXY_MODE` / `MICROAPPS_GIT_URL` are set here (not `backend/.env`).
- Compose forwards `WORKFLOW_MAX_RUN_SECONDS` and
  `WORKFLOW_IDLE_TIMEOUT_SECONDS` from `deploy/.env`, defaulting to 10800 and
  600 seconds. The runner uses Settings directly; do not add independent
  timeout defaults or ignore values absent from `model_fields_set`.

- Ollama is pinned through `OLLAMA_IMAGE` (0.40.6 default). Use
  `just deploy-ollama-pull` / `just deploy-ollama-upgrade` to update only that
  service and preserve `ollama_data`. Provision `clef:cloud` before releasing
  enabled room/topic decisions; startup validates server and model capability.
