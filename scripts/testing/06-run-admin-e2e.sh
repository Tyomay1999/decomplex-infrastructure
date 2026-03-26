#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_DIR="$ROOT_DIR/scripts/testing/shared"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/prepare-environment.sh"

WORKSPACE_DIR="$ROOT_DIR/workspace/decomplex"
REPOS_DIR="$WORKSPACE_DIR/repos"

ADMIN_REPO_DIR="$REPOS_DIR/admin-panel"
BACKEND_HEALTH_URL="http://127.0.0.1:4100/health"

wait_for_backend() {
  local max_attempts=60
  local attempt=1

  log_step "Waiting for backend readiness..."

  until curl -fsS "$BACKEND_HEALTH_URL" >/dev/null 2>&1; do
    if (( attempt >= max_attempts )); then
      fail "Backend is not ready: $BACKEND_HEALTH_URL"
    fi

    echo "… backend is not ready yet ($attempt/$max_attempts)"
    sleep 2
    ((attempt++))
  done

  log_ok "Backend is ready."
}

install_admin_dependencies() {
  require_file "package.json"

  if [[ ! -d node_modules ]]; then
    log_step "node_modules not found, installing dependencies with npm ci..."
    npm ci
  else
    log_ok "node_modules already exists, skipping npm ci."
  fi
}

main() {
  log_step "Running admin e2e flow..."

  prepare_common_environment
  require_dir "$ADMIN_REPO_DIR"

  cd "$ADMIN_REPO_DIR"

  install_admin_dependencies
  wait_for_backend

  log_step "Building admin app..."
  npm run build

  log_step "Running admin e2e tests..."
  npm run e2e

  log_ok "Admin e2e flow completed successfully."
}

main "$@"