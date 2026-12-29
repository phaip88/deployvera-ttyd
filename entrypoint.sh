#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-7681}"

if [[ -n "${KOMARI_ENDPOINT:-}" && -n "${KOMARI_TOKEN:-}" ]]; then
  echo "[entrypoint] Starting komari-agent supervisor..."
  (
    while true; do
      # shellcheck disable=SC2086
      /usr/local/bin/komari-agent -e "${KOMARI_ENDPOINT}" -t "${KOMARI_TOKEN}" ${KOMARI_EXTRA_ARGS:-} || true
      echo "[entrypoint] komari-agent exited, restarting in 5s..."
      sleep 5
    done
  ) &
else
  echo "[entrypoint] KOMARI_ENDPOINT / KOMARI_TOKEN not set; skipping komari-agent."
fi

if [[ -n "${TTYD_USER:-}" && -n "${TTYD_PASS:-}" ]]; then
  echo "[entrypoint] Starting ttyd with Basic Auth on port ${PORT}..."
  exec /usr/local/bin/ttyd -W -p "${PORT}" -c "${TTYD_USER}:${TTYD_PASS}" bash -l
else
  echo "[entrypoint] TTYD_USER / TTYD_PASS not set; serving placeholder health endpoint on port ${PORT}."
  exec python3 -c "
import http.server, os, socketserver
port = int(os.environ.get('PORT', '7681'))
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b'{\"status\":\"waiting_for_credentials\"}\n'
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self, *args):
        pass
with socketserver.TCPServer(('0.0.0.0', port), H) as httpd:
    httpd.serve_forever()
"
fi
