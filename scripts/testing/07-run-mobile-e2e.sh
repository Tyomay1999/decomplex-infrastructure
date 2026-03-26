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
LOGS_DIR="$WORKSPACE_DIR/logs"
ARTIFACTS_DIR="$WORKSPACE_DIR/artifacts"

MOBILE_REPO_DIR="$REPOS_DIR/mobile-app"
MOBILE_PID_FILE="$ARTIFACTS_DIR/mobile.pid"
MOBILE_LOG_FILE="$LOGS_DIR/mobile-runtime.log"

BACKEND_HEALTH_URL="http://127.0.0.1:4100/health"
MOBILE_BASE_URL="http://127.0.0.1:4173"

cleanup() {
  if [[ -f "$MOBILE_PID_FILE" ]]; then
    local mobile_pid
    mobile_pid="$(cat "$MOBILE_PID_FILE")"

    if kill -0 "$mobile_pid" >/dev/null 2>&1; then
      log_step "Stopping mobile runtime (PID: $mobile_pid)..."
      kill "$mobile_pid" >/dev/null 2>&1 || true
      wait "$mobile_pid" 2>/dev/null || true
    fi

    rm -f "$MOBILE_PID_FILE"
  fi
}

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

wait_for_mobile() {
  local max_attempts=60
  local attempt=1

  log_step "Waiting for mobile web runtime readiness..."

  until curl -fsS "$MOBILE_BASE_URL" >/dev/null 2>&1; do
    if (( attempt >= max_attempts )); then
      fail "Mobile web runtime is not ready: $MOBILE_BASE_URL"
    fi

    echo "… mobile web runtime is not ready yet ($attempt/$max_attempts)"
    sleep 2
    ((attempt++))
  done

  log_ok "Mobile web runtime is ready."
}

install_mobile_dependencies() {
  require_file "package.json"

  if [[ ! -d node_modules ]]; then
    log_step "node_modules not found, installing dependencies with npm ci..."
    npm ci
  else
    log_ok "node_modules already exists, skipping npm ci."
  fi
}

start_mobile_runtime() {
  log_step "Starting mobile web runtime..."
  npm run e2e:web:serve > "$MOBILE_LOG_FILE" 2>&1 &
  local mobile_pid=$!
  echo "$mobile_pid" > "$MOBILE_PID_FILE"
  log_ok "Mobile runtime started in background (PID: $mobile_pid)."
}

main() {
  trap cleanup EXIT

  log_step "Running mobile web e2e flow..."

  prepare_common_environment
  require_dir "$MOBILE_REPO_DIR"

  mkdir -p "$LOGS_DIR" "$ARTIFACTS_DIR"

  wait_for_backend

  cd "$MOBILE_REPO_DIR"

  install_mobile_dependencies

  log_step "Building mobile web export..."
  npm run e2e:web:build

  [[ -d "$MOBILE_REPO_DIR/dist" ]] || fail "Mobile dist directory not found after build."

  start_mobile_runtime
  wait_for_mobile

  log_step "Running mobile e2e tests..."
  npm run e2e:web

  log_ok "Mobile web e2e flow completed successfully."
}

main "$@"