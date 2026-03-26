#!/usr/bin/env bash

set -euo pipefail

echo "▶ Starting backend e2e runtime..."

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORKSPACE_DIR="$ROOT_DIR/workspace/decomplex"
REPOS_DIR="$WORKSPACE_DIR/repos"
BACKEND_REPO_DIR="$REPOS_DIR/backend"
LOGS_DIR="$WORKSPACE_DIR/logs"

mkdir -p "$LOGS_DIR"

BACKEND_HEALTH_URL="http://127.0.0.1:4100/health"
BACKEND_COMPOSE_FILE="docker-compose.e2e.yml"
BACKEND_SERVICE_NAME="backend-e2e"

DOCKERIGNORE_FILE=""
DOCKERIGNORE_BACKUP=""
PATCHED_DOCKERIGNORE="false"

fail() {
  echo "❌ $1" >&2
  exit 1
}

cleanup_on_error() {
  echo "⚠ Backend e2e step failed. Stopping backend runtime..."

  if [[ -d "$BACKEND_REPO_DIR" ]]; then
    cd "$BACKEND_REPO_DIR" || true
    docker compose -f "$BACKEND_COMPOSE_FILE" down -v || true
  fi

  restore_dockerignore || true
}

restore_dockerignore() {
  if [[ "$PATCHED_DOCKERIGNORE" == "true" && -n "$DOCKERIGNORE_BACKUP" && -f "$DOCKERIGNORE_BACKUP" ]]; then
    mv "$DOCKERIGNORE_BACKUP" "$DOCKERIGNORE_FILE"
    echo "✔ Restored original .dockerignore"
    PATCHED_DOCKERIGNORE="false"
  fi
}

patch_dockerignore_for_dist() {
  DOCKERIGNORE_FILE="$BACKEND_REPO_DIR/.dockerignore"

  if [[ ! -f "$DOCKERIGNORE_FILE" ]]; then
    echo "▶ No .dockerignore found, skipping patch."
    return
  fi

  if grep -qx 'dist' "$DOCKERIGNORE_FILE"; then
    DOCKERIGNORE_BACKUP="$BACKEND_REPO_DIR/.dockerignore.bak.e2e"
    cp "$DOCKERIGNORE_FILE" "$DOCKERIGNORE_BACKUP"
    grep -vx 'dist' "$DOCKERIGNORE_BACKUP" > "$DOCKERIGNORE_FILE"
    PATCHED_DOCKERIGNORE="true"
    echo "✔ Patched .dockerignore to allow dist/"
  else
    echo "▶ .dockerignore does not exclude dist, no patch needed."
  fi
}

wait_for_backend() {
  local max_attempts=60
  local attempt=1

  echo "▶ Waiting for backend healthcheck..."

  until curl -fsS "$BACKEND_HEALTH_URL" >/dev/null 2>&1; do
    if (( attempt >= max_attempts )); then
      fail "Backend did not become healthy in time: $BACKEND_HEALTH_URL"
    fi

    echo "… backend is not ready yet ($attempt/$max_attempts)"
    sleep 2
    ((attempt++))
  done

  echo "✔ Backend is healthy."
}

run_backend_migrations() {
  echo "▶ Checking backend migration runner inside container..."
  docker compose -f "$BACKEND_COMPOSE_FILE" exec -T "$BACKEND_SERVICE_NAME" sh -c 'test -f dist/database/runMigrations.js'

  echo "▶ Running backend migrations..."
  docker compose -f "$BACKEND_COMPOSE_FILE" exec -T "$BACKEND_SERVICE_NAME" node dist/database/runMigrations.js

  echo "✔ Backend migrations completed."
}

run_backend_seeders() {
  echo "▶ Checking backend seeder runner inside container..."
  docker compose -f "$BACKEND_COMPOSE_FILE" exec -T "$BACKEND_SERVICE_NAME" sh -c 'test -f dist/database/runSeeders.js'

  echo "▶ Running backend seeders..."
  docker compose -f "$BACKEND_COMPOSE_FILE" exec -T "$BACKEND_SERVICE_NAME" node dist/database/runSeeders.js

  echo "✔ Backend seeders completed."
}

prepare_backend_database() {
  echo "▶ Preparing backend database state for e2e..."
  run_backend_migrations
  run_backend_seeders
  echo "✔ Backend database is ready for e2e."
}

trap cleanup_on_error ERR

[[ -d "$BACKEND_REPO_DIR" ]] || fail "Backend repo not found: $BACKEND_REPO_DIR"

cd "$BACKEND_REPO_DIR"

echo "▶ Building backend dist..."
npm run build

if [[ ! -d "$BACKEND_REPO_DIR/dist" ]]; then
  fail "Backend build completed but dist directory not found."
fi

patch_dockerignore_for_dist

echo "▶ Starting backend docker compose..."
docker compose -f "$BACKEND_COMPOSE_FILE" up -d --build

restore_dockerignore

wait_for_backend

sleep 2

prepare_backend_database

echo "▶ Running backend e2e tests..."
npm run test:e2e:docker

echo "✅ Backend e2e completed successfully."
echo "▶ Backend runtime remains active for frontend e2e steps."