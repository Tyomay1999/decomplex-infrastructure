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

WEB_REPO_DIR="$REPOS_DIR/web-app"
BACKEND_HEALTH_URL="http://127.0.0.1:4100/health"
INSTALL_PLAYWRIGHT_DEPS="${INSTALL_PLAYWRIGHT_DEPS:-0}"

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

install_web_dependencies() {
  require_file "package.json"

  if [[ ! -d node_modules ]]; then
    log_step "node_modules not found, installing dependencies with npm ci..."
    npm ci
  else
    log_ok "node_modules already exists, skipping npm ci."
  fi
}

install_playwright_browsers() {
  log_step "Installing Playwright browsers for web..."
  npx playwright install
}

install_playwright_system_deps_if_requested() {
  if [[ "$INSTALL_PLAYWRIGHT_DEPS" != "1" ]]; then
    log_step "Skipping Playwright system deps install (set INSTALL_PLAYWRIGHT_DEPS=1 to enable)."
    return 0
  fi

  prepare_playwright_environment
}

main() {
  log_step "Running web e2e flow..."

  prepare_common_environment
  require_dir "$WEB_REPO_DIR"

  cd "$WEB_REPO_DIR"

  install_web_dependencies
  install_playwright_browsers
  install_playwright_system_deps_if_requested

  wait_for_backend

  log_step "Building web app..."
  npm run build

  log_step "Running web e2e tests..."
  npm run e2e

  log_ok "Web e2e flow completed successfully."
}

main "$@"