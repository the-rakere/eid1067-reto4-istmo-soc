#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
docker compose -f "$ROOT/servicios/wazuh/docker-compose.yml" up -d --build
docker compose -f "$ROOT/servicios/glpi/docker-compose.yml" up -d --build
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
