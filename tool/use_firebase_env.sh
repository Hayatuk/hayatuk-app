#!/bin/sh
# Picks the Firebase web config for a build, the way Gradle picks
# android/app/src/<flavor>/google-services.json. Run before
# `flutter run -d chrome` or `flutter build web`:
#
#   tool/use_firebase_env.sh dev
#   tool/use_firebase_env.sh prod
set -eu

env="${1:-}"
case "$env" in
  dev|prod) ;;
  *) echo "usage: $0 dev|prod" >&2; exit 2 ;;
esac

root="$(cd "$(dirname "$0")/.." && pwd)"
src="$root/lib/firebase/web/$env/firebase-config.js"
if [ ! -s "$src" ]; then
  echo "missing or empty $src — copy lib/firebase/web/firebase-config.js.example and fill it in" >&2
  exit 1
fi
cp "$src" "$root/web/firebase-config.js"
echo "web/firebase-config.js <- lib/firebase/web/$env/firebase-config.js"
