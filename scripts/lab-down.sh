#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
docker compose -f "$ROOT/servicios/glpi/docker-compose.yml" down
docker compose -f "$ROOT/servicios/wazuh/docker-compose.yml" down
