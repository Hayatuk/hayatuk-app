#!/bin/sh
set -eu

env="${1:-}"
case "$env" in
  dev) default_tag=stg; default_url="" ;;
  prod) default_tag=prod; default_url="https://app.hayatuk.org" ;;
  *) echo "usage: $0 dev|prod [tag]" >&2; exit 2 ;;
esac
tag="${2:-$default_tag}"
url="${WEB_APP_URL:-$default_url}"
: "${FCM_VAPID_KEY:?set FCM_VAPID_KEY to the Web Push key of the $env Firebase project}"
[ -n "$url" ] || { echo "set WEB_APP_URL (the web app's https address) for $env" >&2; exit 2; }
platform="${PLATFORM:-linux/amd64}"
image="ghcr.io/hayatuk/hayatuk-web:$tag"

cd "$(dirname "$0")/.."
[ -s "lib/firebase/firebase_options_$env.dart" ] || {
  echo "missing lib/firebase/firebase_options_$env.dart" >&2; exit 1; }
tool/use_firebase_env.sh "$env"

flutter build web --wasm --release \
  --dart-define=ENV="$env" \
  --dart-define=API_URL="$url/api/v1" \
  --dart-define=FCM_VAPID_KEY="$FCM_VAPID_KEY"

docker build --platform "$platform" -f web/deploy/Dockerfile -t "$image" .
echo "built $image ($platform) for $url — push with: docker push $image"
