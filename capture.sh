#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?CAPTURE_URL is required}" "${CAPTURE_DIR:?CAPTURE_DIR is required}"
export CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-#menu}"
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p node -e "const {pathToFileURL}=require('node:url');import(pathToFileURL(process.env.RUNTIME_DIR+'/scripts/default-capture.mjs').href)"
