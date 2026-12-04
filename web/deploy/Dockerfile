# Serves the Flutter web build (the iPhone web app). Build `build/web` first:
#   flutter build web --release --dart-define=ENV=prod ...
#   docker build -f web/deploy/Dockerfile .
# On the server, the main Caddy sends app.hayatuk.org/api/* to the backend and
# everything else to this container.
FROM caddy:2-alpine
COPY web/deploy/Caddyfile /etc/caddy/Caddyfile
COPY build/web /srv
EXPOSE 80
