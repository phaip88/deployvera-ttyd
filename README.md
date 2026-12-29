# deployvera-ttyd

Containerized `ttyd` Web Terminal with optional `komari-agent` monitoring daemon.

## Environment Variables

- `PORT` (default `7681`): HTTP/WebSocket listening port.
- `TTYD_USER` / `TTYD_PASS`: Basic Auth credentials for `ttyd`. When unset, the container serves a placeholder health endpoint instead of exposing an unauthenticated shell.
- `KOMARI_ENDPOINT` / `KOMARI_TOKEN`: Optional Komari Monitor endpoint URL and node token.
- `KOMARI_EXTRA_ARGS`: Optional extra flags passed to `komari-agent`.
