# Environment Variables (backend `.env`)

Settings are defined in `backend/app/core/config.py` (pydantic-settings). Keep
this file current: new env vars get documented here in the same commit (and in
`deploy/.env.example` if prod needs them).

```
SECRET_KEY=                      # Required — JWT signing key
DATABASE_URL=postgresql+asyncpg://garbanzo:garbanzo_dev@localhost:5432/garbanzo_ai

LLM_PROVIDER=ollama                                 # "ollama" or "openai" (Gufo, llama-server, vLLM, etc.)
OLLAMA_BASE_URL=http://host.docker.internal:11434   # use http://localhost:11434 on native host (also used for embeddings + local decisions)
OPENAI_BASE_URL=                                    # required when LLM_PROVIDER=openai or TOPIC_CURATOR_PROVIDER=openai (e.g. http://host.docker.internal:8090/v1)
OPENAI_API_KEY=                                     # optional Bearer token for OPENAI_BASE_URL
OPENAI_LORA_MODELS=                                 # optional JSON mapping virtual model IDs to {base_model, lora: [{id, scale}], name?, description?} for per-request Gufo LoRAs
WEB_SEARCH_PROVIDER=ollama                          # "ollama" (hosted web_search/web_fetch) or "searxng" (self-hosted JSON search + direct fetch)
SEARXNG_BASE_URL=                                   # required when WEB_SEARCH_PROVIDER=searxng (e.g. http://searxng:8080)
OLLAMA_API_KEY=                                     # optional cloud/MCP bearer key read from process env (when WEB_SEARCH_PROVIDER=ollama)
DEFAULT_MODEL=deepseek-v4.1-flash:cloud        # multimodal chats and general internal calls
MEMORY_EXTRACTION_MODEL=deepseek-v4.1-flash:cloud    # daily automatic memory extraction
SCHEDULED_ACTION_MODEL=deepseek-v4.1-flash:cloud     # scheduled actions without an explicit model
LLM_CONTEXT_WINDOW=300000    # total context: prompt, history, tools and generated response;
                              # clamped to the model's supported maximum
MEMORY_TOKEN_BUDGET=4000     # injected user-memory token cap per turn
KB_TOKEN_BUDGET=8000         # injected knowledge-base token cap per turn
MEMORY_TOP_K=20              # max retrieved user memories before budget trim
LLM_IMAGE_MAX_DIM=1024       # max pixel edge before vision storage/inference
TOOL_RESULT_MAX_CHARS=32000  # generic per-result persistence/model cap; web tools use smaller excerpts

# Primary-chat topic context: realtime provisional + hourly deterministic manifest + optional 1-call/user curator (never per-topic). Threads use legacy.
TOPIC_CONTEXT_ENABLED=true
TOPIC_CONTEXT_TOKEN_BUDGET=12000
TOPIC_CONSOLIDATION_INTERVAL_MINUTES=60
TOPIC_CONSOLIDATION_CONCURRENCY=2  # max concurrent dirty-user jobs (still 1 curator call/user)
TOPIC_REALTIME_BATCH_SIZE=100

# Blank TOPIC_CURATOR_MODEL is a fatal misconfiguration when TOPIC_CONTEXT_ENABLED is on
# (Settings defaults to "" so operators must choose an explicit local or cloud model).
# Local Ollama or local OpenAI-compatible hosts (loopback / host.docker.internal / gufo)
# are allowed in local_only; :cloud or remote hosts require cloud_allowed
# (filtered manifest, untrusted JSON, retry once). Changing model/prompt re-queues topics.
TOPIC_CURATOR_PROVIDER=ollama
TOPIC_CURATOR_MODEL=
TOPIC_CURATOR_THINKING=medium
TOPIC_CONTEXT_PRIVACY_MODE=local_only
# Cloud opt-in example: TOPIC_CURATOR_MODEL=deepseek-v4.1-flash:cloud + TOPIC_CONTEXT_PRIVACY_MODE=cloud_allowed

# STT: "local" (in-process faster-whisper) or "remote" (Docker container)
STT_MODE=local
STT_MODEL=Systran/faster-whisper-small  # multilingual, CPU-friendly default
STT_DEVICE=auto          # "auto", "cpu", or "cuda"
STT_LANGUAGE=auto        # server default when a request omits `language`; "auto"
                         # detects per clip, or force an ISO code (e.g. "en").
                         # POST /stt/transcribe's per-request `language` field
                         # always overrides this for that request (idea 13).
STT_BEAM_SIZE=1
STT_VAD_MAX_DURATION=10.0
FASTER_WHISPER_URL=http://localhost:8010  # only used if stt_mode=remote

TTS_DEVICE=auto          # "auto", "cpu", or "cuda"; forced cuda fails if unavailable
KOKORO_MODEL_DIR=data/kokoro/models/v1_0
KOKORO_VOICES_DIR=data/kokoro/voices

# Pocket read-aloud runs in a separate supervised process on localhost for dev
# and on the private Compose network in production. Both sides must use the
# same strong secret. Local `just be-dev`/`just dev*` generate a per-run secret.
READ_ALOUD_WORKER_URL=http://127.0.0.1:8021
READ_ALOUD_WORKER_TOKEN=       # Required when read-aloud sessions are enabled
READ_ALOUD_CACHE_DIR=/tmp/garbanzo-read-aloud  # Backend MP3 segment cache; writable, private
# Worker environment only: obtain HF access locally with
# `just read-aloud-hf-login`; production sets HF_TOKEN in deploy/.env.
# The Spanish checkpoint and Lola reference are gated model assets.
HF_TOKEN=
HF_HOME=                       # Optional private worker model cache path
POCKET_TTS_CACHE_DIR=          # Optional private worker conditioning cache

ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=30

# Persist unexpected authenticated backend/chat failures as admin-triaged bug
# reports. Set false to keep these failures in logs only.
AUTO_ERROR_REPORTS=true

# Dev helpers
TEST_USER_EMAIL=          # Optional — auto-creates test user on startup
TEST_USER_PASSWORD=

# Admin promotion & CORS / Rate limiting
CORS_ORIGINS=http://localhost:3000,http://localhost:8000
ADMIN_EMAILS=
RATE_LIMIT_ENABLED=false
RATE_LIMIT_CHAT_PER_MINUTE=20
RATE_LIMIT_TTS_PER_MINUTE=30
RATE_LIMIT_STT_PER_MINUTE=30
RATE_LIMIT_SYSTEM_PROMPT_GENERATE_PER_MINUTE=10

# Knowledge Base / RAG
EMBEDDING_MODEL=nomic-embed-text
EMBEDDING_DIM=768
KB_CHUNK_SIZE=1000
KB_CHUNK_OVERLAP=150
KB_TOP_K=10
KB_MAX_FILE_SIZE_MB=25
KB_MIN_SCORE=0.35
KB_SEMANTIC_WEIGHT=0.7
KB_BACKGROUND_EMBEDDING=true

# Reverse geocoding for opt-in coarse location (dynamic <context> block).
# Default is the public instance; self-host to keep coordinates on-prem.
NOMINATIM_URL=https://nominatim.openstreetmap.org

# Firebase Cloud Messaging (push notifications)
FIREBASE_CREDENTIALS_PATH=firebase-service-account.json

# Native auto-updater release feed
GITHUB_REPO=JorgeGarciaIrazabal/garbanzo-ai  # owner/name whose Releases feed
                                             # GET /api/v1/version/latest
# APP_VERSION — reported by GET /api/v1/health. Not set by hand: deploys bake
# the release tag in via the Docker build arg (scripts/deploy.sh); defaults to
# "0.0.0-dev" outside a release image.

# Multi-agent room auto-judge model (must be pulled in local Ollama)
ROOM_AUTO_JUDGE_MODEL=deepseek-v4.1-flash:cloud

# Delegated workflow runs (idea 18). A run is bounded by evidence of life
# rather than by the clock: OpenCode 2 emits SSE heartbeat comments every ~15 s and the
# runner forwards it, so a healthy run keeps resetting the idle timer even while
# the model is thinking or a tool is running long. The ceiling is only a
# backstop so a run can't hold a snapshot (and a port) forever.
WORKFLOW_MAX_RUN_SECONDS=10800        # 3 hours, hard ceiling
WORKFLOW_IDLE_TIMEOUT_SECONDS=600     # 10 minutes with NO signal at all → end the run

# Both durations must be positive integer seconds. The runner uses these
# Settings defaults even when no environment override is supplied. Production
# Compose forwards both variables from deploy/.env with the defaults above.

# Micro-apps agentic workspace (dev points at a locally-managed repo)
MICROAPPS_REPO_PATH=/abs/path/to/micro-apps
MICROAPPS_DEV_PORT_BASE=8100
MICROAPPS_OPENCODE_BIN=opencode
MICROAPPS_PUBLISH_REMOTE=origin
MICROAPPS_WORKTREES_DIR=.worktrees
MICROAPPS_OPENCODE_MODEL=ollama/deepseek-v4.1-flash:cloud
MICROAPPS_PULL_INTERVAL_MINUTES=10
# Deployment-only (set via deploy/docker-compose.yml, not backend/.env):
#   MICROAPPS_GIT_URL      — clone URL; also enables the periodic sync job
#   MICROAPPS_PROXY_MODE   — serve the panel via the backend /micro-apps proxy
# Deploy-script-only (read from deploy/.env by scripts/deploy.sh on the host):
#   ANDROID_KEYSTORE_PATH / ANDROID_KEYSTORE_ALIAS
#   ANDROID_KEYSTORE_PASSWORD / ANDROID_KEY_PASSWORD
#       — permanent local APK signing, generated once by
#         `just deploy-android-signing-setup`; never commit or rotate casually
```

> Prod secrets (tunnel token or ngrok authtoken, prod DB password, SECRET_KEY,
> git/SSH settings) live in `deploy/.env` — see `deploy/.env.example`. Public
> routing uses `PUBLIC_TUNNELS=ngrok|cloudflare|both`; dual mode requires
> `PUBLIC_APP_URL` matching one enabled HTTPS origin. Cloudflare mode requires
> `CLOUDFLARE_DOMAIN` and `CLOUDFLARE_TUNNEL_TOKEN`. See `deploy/README.md`.

For production Docker deployments, use `STT_DEVICE=cpu` and `TTS_DEVICE=cpu`
for the compact portable image, or set both to `cuda` to install the shared
CUDA 12.6 PyTorch/cuBLAS/cuDNN stack and grant the backend GPU access. `auto` is
useful for direct backend runs; the deployment script builds it with the CPU
wheel to avoid adding CUDA to machines that may not have a GPU.

The read-aloud service uses a pinned Pocket package revision and pinned English
and Spain Spanish checkpoint weights with int8 CPU inference. Its
production container has a 6 GiB memory limit and separate persistent model
caches; `READ_ALOUD_WORKER_URL` is fixed to `http://read-aloud:8021` in Compose.
Set both `READ_ALOUD_WORKER_TOKEN` and `HF_TOKEN` in `deploy/.env` before
building the release. The worker binds no public port. Talk Mode and the
legacy `/tts/speak` endpoints continue to use Kokoro and the settings above.
The backend's `READ_ALOUD_CACHE_DIR` stores continuous session MP3 files in a private directory
with a 512 MiB total cache budget. Sessions and their files expire after 30
minutes idle; leftovers from an earlier backend process are deleted at startup.
The production default is an ephemeral path inside the backend container.


## Typed decisions

`DECISION_MODEL=clef:cloud` selects the model for the separate System One API,
not chat generation. `ROOM_DECISIONS_ENABLED` and `TOPIC_DECISIONS_ENABLED`
default to false in Settings; production Compose defaults both to true.
`DECISION_TIMEOUT_SECONDS=10` is a positive finite total HTTP deadline.
Provision the model and a supported Ollama server before enabling these flags.
Enabled features fail startup for unavailable/misconfigured decision capability;
runtime errors are surfaced without a model fallback. Local-only topic privacy
blocks cloud tags, including size/dated `-cloud` aliases and metadata-advertised
cloud execution. Unmarked aliases require positive local-weight metadata at
startup rather than an assumption that they run locally. Cloud topic decisions require `cloud_allowed`; local-only
installations using cloud room decisions should disable topic decisions.

`OLLAMA_IMAGE` selects the production server image, default
`ollama/ollama:0.40.6`. Clef cloud proxy requires at least 0.40.5; local Clef
requires 0.35.1. Upgrade only the Ollama service with `just deploy-ollama-pull`
then `just deploy-ollama-upgrade`, preserving its model/sign-in volume.
