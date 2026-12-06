#!/usr/bin/env bash
# Shared local development supervisor for Pocket read-aloud + FastAPI + optional Docker/frontend.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

export PATH="$HOME/.local/bin:$PATH"

WITH_DOCKER=false
PORT="8000"
WORKER_PORT="8021"
HOST="0.0.0.0"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --with-docker) WITH_DOCKER=true; shift ;;
    --port) PORT="${2:?--port requires a value}"; shift 2 ;;
    --worker-port) WORKER_PORT="${2:?--worker-port requires a value}"; shift 2 ;;
    --host) HOST="${2:?--host requires a value}"; shift 2 ;;
    --) shift; break ;;
    *) break ;;
  esac
done

if [[ "$WITH_DOCKER" == true ]]; then
  if lsof -ti:"$PORT" > /dev/null 2>&1; then
    PIDS=$(lsof -ti:"$PORT" | tr '\n' ' ')
    printf "Port %s is in use by PID(s) %s. Kill? [y/N] " "$PORT" "$PIDS"
    read -r answer
    if [[ "$answer" =~ ^[Yy]$ ]]; then
      lsof -ti:"$PORT" | xargs kill
      echo "Killed."
    else
      echo "Aborting."
      exit 1
    fi
  fi
  docker compose up -d
fi

export READ_ALOUD_WORKER_TOKEN="${READ_ALOUD_WORKER_TOKEN:-$(openssl rand -hex 32)}"
export READ_ALOUD_WORKER_URL="${READ_ALOUD_WORKER_URL:-http://127.0.0.1:${WORKER_PORT}}"

(cd scripts/read_aloud_service && uv run --frozen uvicorn app:app --host 127.0.0.1 --port "$WORKER_PORT") &
WORKER_PID=$!

if [[ $# -eq 0 ]]; then
  trap 'kill "$WORKER_PID" 2>/dev/null || true' EXIT INT TERM
  cd backend
  uv run uvicorn app.main:app --reload --host "$HOST" --port "$PORT"
else
  echo "Starting backend on :${PORT} and Pocket read-aloud worker on :${WORKER_PORT}..."
  (cd backend && uv run uvicorn app.main:app --reload --host "$HOST" --port "$PORT") &
  BACKEND_PID=$!
  trap 'kill "$BACKEND_PID" "$WORKER_PID" 2>/dev/null || true' EXIT INT TERM
  "$@"
fi
