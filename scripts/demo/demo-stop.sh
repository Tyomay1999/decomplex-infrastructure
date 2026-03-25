#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
COMPOSE_FILE="$REPO_ROOT/compose/docker-compose.demo.yml"

echo "Stopping Decomplex demo environment..."
docker compose -f "$COMPOSE_FILE" --profile seed down --remove-orphans
echo "Decomplex demo environment stopped."