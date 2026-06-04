#!/usr/bin/env bash
# scripts/print_positions.sh
# Polls the backend /vehicles endpoint every second and prints id,lat,lon.
# Usage:
#   ./scripts/print_positions.sh        # parsed output (uses jq if available)
#   ./scripts/print_positions.sh --raw  # raw JSON every second
#   ./scripts/print_positions.sh --once # do a single fetch and exit (parsed)
#   ./scripts/print_positions.sh --once --raw # single raw fetch

URL="http://127.0.0.1:8000/vehicles"
INTERVAL=1
#!/usr/bin/env bash
# scripts/print_positions.sh
# Polls the backend /vehicles endpoint every second and prints id,lat,lon.
# Usage:
#   ./scripts/print_positions.sh        # parsed output (uses jq if available)
#   ./scripts/print_positions.sh --raw  # raw JSON every second
#   ./scripts/print_positions.sh --once # do a single fetch and exit (parsed)
#   ./scripts/print_positions.sh --once --raw # single raw fetch

URL="http://127.0.0.1:8000/vehicles"
INTERVAL=1
MODE="parsed"
ONCE=0

for arg in "$@"; do
  case "$arg" in
    --raw) MODE="raw" ;;
    --once) ONCE=1 ;;
    -h|--help)
      sed -n '1,120p' "$0"
      exit 0
      ;;
    *) ;;
  esac
done

has_jq=0
if command -v jq >/dev/null 2>&1; then
  has_jq=1
fi

fetch_and_print() {
  if [ "$MODE" = "raw" ]; then
    curl -sS "$URL" || echo "ERROR: curl failed"
  else
    if [ $has_jq -eq 1 ]; then
      curl -sS "$URL" | jq -r '.vehicles[] | "id:\(.id)\tlat:\(.lat)\tlon:\(.lon)"' || echo "ERROR: curl/jq failed"
    else
      # Fallback to a rough awk/parsing if jq is not available
      curl -sS "$URL" | tr '{' '\n' | sed -n 's/.*"id"\s*:\s*"\([^"]*\)".*/id:\1/p; s/.*"lat"\s*:\s*\([0-9eE+-.]*\).*/lat:\1/p; s/.*"lon"\s*:\s*\([0-9eE+-.]*\).*/lon:\1/p' | paste - - - | sed 's/\t/\t/g' || echo "ERROR: curl/parse failed"
    fi
  fi
}

if [ $ONCE -eq 1 ]; then
  fetch_and_print
  exit 0
fi

while true; do
  fetch_and_print
  echo
  sleep $INTERVAL
done
done
