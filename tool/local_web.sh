#!/bin/sh
# Runs the web app locally behind Caddy, on one origin with the API (no CORS),
# the same way app.hayatuk.org works on the server.
#
#   tool/local_web.sh                         # API from `make dev` on :3000
#   tool/local_web.sh https://<your-api-host>  # a remote API (e.g. staging)
#
# Then, in another terminal:
#   tool/use_firebase_env.sh dev
#   flutter run -d web-server --web-hostname 127.0.0.1 --web-port 5050 \
#     --dart-define=ENV=dev \
#     --dart-define=API_URL=http://localhost:8080/api/v1 \
#     --dart-define=FCM_VAPID_KEY=<dev vapid key>
# and open http://localhost:8080 in Chrome (not :5050).
set -eu

command -v caddy >/dev/null || { echo "caddy not found: brew install caddy" >&2; exit 1; }

export API_UPSTREAM="${1:-http://127.0.0.1:3000}"
export FLUTTER_UPSTREAM="${FLUTTER_UPSTREAM:-127.0.0.1:5050 [::1]:5050}"
export PROXY_PORT="${PROXY_PORT:-8080}"

echo "http://localhost:$PROXY_PORT  ->  /api/* $API_UPSTREAM, rest $FLUTTER_UPSTREAM"
exec caddy run --adapter caddyfile --config "$(dirname "$0")/local-web/Caddyfile"
