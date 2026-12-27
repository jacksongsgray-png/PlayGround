#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}" "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence directory}" "${RUNTIME_DIR:?}"

printf '[%s] Capture desktop and mobile views from %s\n' "$(date -Is)" "$CAPTURE_URL"
/usr/bin/time -p env CAPTURE_STRICT=1 node "$RUNTIME_DIR/scripts/default-capture.mjs"
