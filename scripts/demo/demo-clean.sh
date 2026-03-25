#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
COMPOSE_FILE="$REPO_ROOT/compose/docker-compose.demo.yml"

echo "Cleaning Decomplex demo environment..."
docker compose -f "$COMPOSE_FILE" --profile seed down -v --remove-orphans || true
docker network prune -f
docker container prune -f
echo "Docker cleanup completed."