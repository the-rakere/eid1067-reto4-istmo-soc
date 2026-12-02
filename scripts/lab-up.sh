#!/usr/bin/env bash
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
set -a && source "$REPO_DIR/.env" && set +a
CMD=(docker-compose); docker compose version >/dev/null 2>&1 && CMD=(docker compose)
docker network inspect istmo_soc_net >/dev/null 2>&1 || docker network create --subnet="${DOCKER_SUBNET:-172.25.0.0/24}" istmo_soc_net
for svc in servicios/wazuh servicios/glpi; do "${CMD[@]}" -f "$REPO_DIR/$svc/docker-compose.yml" up -d --build; done
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
