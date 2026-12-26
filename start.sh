#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
export PORT

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    /usr/bin/time -p npm ci --no-audit --no-fund
  else
    /usr/bin/time -p npm install --no-audit --no-fund
  fi
  if node -e "const p=require('./package.json');process.exit(p.scripts?.build?0:1)"; then
    /usr/bin/time -p npm run build
  fi
fi

STATIC_DIR="$PROJECT_DIR"
if [[ -f "$PROJECT_DIR/dist/index.html" ]]; then
  STATIC_DIR="$PROJECT_DIR/dist"
elif [[ ! -f "$PROJECT_DIR/index.html" ]]; then
  echo "No built static index.html found in $PROJECT_DIR or $PROJECT_DIR/dist" >&2
  exit 1
fi

mkdir -p "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR is required}"
/usr/bin/time -p python3 -c 'import json,os,sys; json.dump({"project":os.path.realpath(sys.argv[1]),"directory":os.path.realpath(sys.argv[2])},open(sys.argv[3],"w"))' "$PROJECT_DIR" "$STATIC_DIR" "$OPENCODE_WEB_DIR/deployment-output.json"
echo "Serving $STATIC_DIR on 0.0.0.0:$PORT"
exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$STATIC_DIR"
