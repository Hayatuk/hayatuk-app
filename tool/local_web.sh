#!/bin/sh
set -eu

command -v caddy >/dev/null || { echo "caddy not found: brew install caddy" >&2; exit 1; }

export API_UPSTREAM="${1:-http://127.0.0.1:3000}"
export FLUTTER_UPSTREAM="${FLUTTER_UPSTREAM:-127.0.0.1:5050 [::1]:5050}"
export PROXY_PORT="${PROXY_PORT:-8080}"

echo "http://localhost:$PROXY_PORT  ->  /api/* $API_UPSTREAM, rest $FLUTTER_UPSTREAM"
exec caddy run --adapter caddyfile --config "$(dirname "$0")/local-web/Caddyfile"
