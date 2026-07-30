#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-1234}"
URL="http://${HOST}:${PORT}/"
server_pid=""

open_browser() {
  if command -v open >/dev/null 2>&1; then
    open "$URL"
  else
    python3 -c 'import sys, webbrowser; webbrowser.open(sys.argv[1])' "$URL"
  fi
}

cleanup() {
  if [[ -n "$server_pid" ]] && kill -0 "$server_pid" 2>/dev/null; then
    kill "$server_pid"
    wait "$server_pid" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

cd "$ROOT_DIR"

if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  echo "Port ${PORT} is already in use. Opening ${URL}."
  open_browser
  exit 0
fi

python3 -m http.server "$PORT" --bind "$HOST" &
server_pid="$!"

sleep 1

if ! kill -0 "$server_pid" 2>/dev/null; then
  wait "$server_pid"
  exit 1
fi

echo "Serving game at ${URL}"
open_browser
echo "Press Ctrl+C to stop the server."

wait "$server_pid"
