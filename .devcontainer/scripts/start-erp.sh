#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
if [[ "${CODESPACES:-}" != "true" || -z "${CODESPACE_NAME:-}" || -z "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]]; then
  echo "Run this script inside a GitHub Codespace." >&2
  exit 1
fi
docker info >/dev/null
docker compose version
env_file=".env.azone-codespaces"
if [[ ! -e "$env_file" ]]; then
  (umask 077; set -o noclobber; printf 'POSTGRES_PASSWORD=%s\nJWT_SECRET=%s\n' "$(openssl rand -hex 24)" "$(openssl rand -hex 32)" > "$env_file")
fi
# Keep the demo reachable only through the Codespaces private forwarded port.
export OE_BIND=127.0.0.1
export OE_PORT=8080
export OE_ALLOWED_ORIGINS="http://localhost:8080,https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
compose=(docker compose --env-file "$env_file" -p azone-erp-demo -f docker-compose.quickstart.yml -f docker-compose.quickstart.image.yml)
"${compose[@]}" pull
"${compose[@]}" up -d --no-build
"${compose[@]}" ps
echo "Check readiness: curl -f http://localhost:8080/api/health"
echo "Open port 8080 from the Ports panel. Keep visibility Private."
echo "Stop containers: docker compose --env-file $env_file -p azone-erp-demo -f docker-compose.quickstart.yml -f docker-compose.quickstart.image.yml stop"
