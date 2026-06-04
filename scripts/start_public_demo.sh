#!/usr/bin/env bash
# Helper to start backend and frontend locally and print ngrok commands to expose them.
# Usage: bash scripts/start_public_demo.sh

set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BACKEND_PY="$ROOT/backend/venv/bin/python"

echo "Starting backend (uvicorn backend.main:app) using venv python..."
if [ -x "$BACKEND_PY" ]; then
  "$BACKEND_PY" -m uvicorn backend.main:app --host 127.0.0.1 --port 8000 &
  sleep 1
  echo "Backend started at http://127.0.0.1:8000"
else
  echo "Warning: backend venv python not found at $BACKEND_PY. Make sure to create venv and install requirements first:" >&2
  echo "  cd backend && python3 -m venv venv && source venv/bin/activate && pip install -r requirements.txt" >&2
  exit 1
fi

echo "Starting frontend static server on port 8080..."
cd "$ROOT/frontend"
python3 -m http.server 8080 &
sleep 1
echo "Frontend started at http://127.0.0.1:8080"

cat <<'EOF'
To expose the backend publicly using ngrok, run in a separate terminal:

  ngrok http 8000

This will print forwarding URLs such as:

  Forwarding    http://abcd1234.ngrok.io -> http://localhost:8000
  Forwarding    https://abcd1234.ngrok.io -> http://localhost:8000

Use the https forwarding URL as the ws param in the frontend. Example:

  http://127.0.0.1:8080/?ws=https://abcd1234.ngrok.io

The frontend will normalize the https URL to use wss://abcd1234.ngrok.io/ws for the WebSocket connection.

If you prefer to expose the frontend too, run:

  ngrok http 8080

and open the forwarding URL in a browser.
EOF

echo
echo "Script finished. Open http://127.0.0.1:8080 in your browser."
