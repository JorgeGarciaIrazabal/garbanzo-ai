#!/usr/bin/env bash
# Compatibility shim forwarding to the canonical controller adapter in scripts/ai_dev/reports.sh.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/../../../scripts/ai_dev/reports.sh" "$@"
