#!/usr/bin/env bash
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ -f "$REPO_DIR/.env" ] && set -a && source "$REPO_DIR/.env" && set +a
CMD=(docker-compose); docker compose version >/dev/null 2>&1 && CMD=(docker compose)
for svc in servicios/glpi servicios/wazuh; do
  if [ "${1:-}" == "--volumes" ]; then "${CMD[@]}" -f "$REPO_DIR/$svc/docker-compose.yml" down -v --remove-orphans
  else "${CMD[@]}" -f "$REPO_DIR/$svc/docker-compose.yml" down --remove-orphans; fi
done
