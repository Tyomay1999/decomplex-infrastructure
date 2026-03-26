#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_DIR="$ROOT_DIR/scripts/testing/shared"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/workspace.sh"

BACKEND_REPO_DIR="$REPOS_DIR/backend"

WEB_PID_FILE="$ARTIFACTS_DIR/web.pid"
MOBILE_PID_FILE="$ARTIFACTS_DIR/mobile.pid"

FORCE_CLEANUP="${FORCE_CLEANUP:-0}"
CLEANUP_CONFIRM_TIMEOUT="${CLEANUP_CONFIRM_TIMEOUT:-15}"

confirm_cleanup() {
  if [[ "$FORCE_CLEANUP" == "1" ]]; then
    return 0
  fi

  if [[ ! -t 0 ]]; then
    log_warn "Non-interactive shell detected. Proceeding with cleanup automatically."
    return 0
  fi

  log_warn "Cleanup will stop runtime processes and remove Docker e2e volumes."

  local answer=""
  if read -r -t "$CLEANUP_CONFIRM_TIMEOUT" -p "Continue cleanup? [Y/n]: " answer; then
    answer="${answer:-Y}"
  else
    log_warn "No response received within ${CLEANUP_CONFIRM_TIMEOUT}s. Proceeding automatically."
    answer="Y"
  fi

  case "$answer" in
    Y|y|Yes|yes) return 0 ;;
    N|n|No|no) return 1 ;;
    *) log_warn "Invalid input. Assuming 'No'."; return 1 ;;
  esac
}

stop_pid_if_exists() {
  local pid_file="$1"
  local label="$2"

  if [[ -f "$pid_file" ]]; then
    local pid
    pid="$(cat "$pid_file")"

    if kill -0 "$pid" >/dev/null 2>&1; then
      log_step "Stopping $label process (PID: $pid)..."
      kill "$pid" >/dev/null 2>&1 || true
      wait "$pid" 2>/dev/null || true
    fi

    rm -f "$pid_file"
    log_ok "Removed $label pid file."
  else
    log_step "No $label pid file found, skipping."
  fi
}

stop_backend_stack_if_exists() {
  if [[ -d "$BACKEND_REPO_DIR" ]]; then
    cd "$BACKEND_REPO_DIR"

    if [[ -f "docker-compose.e2e.yml" ]]; then
      log_step "Stopping backend docker e2e stack..."
      docker compose -f docker-compose.e2e.yml down -v || true
      log_ok "Backend docker e2e stack stopped."
    else
      log_step "docker-compose.e2e.yml not found, skipping backend stack shutdown."
    fi
  else
    log_step "Backend repo not found, skipping backend stack shutdown."
  fi
}

main() {
  log_step "Running cleanup..."

  ensure_workspace_root
  ensure_directory_path "$WORKSPACE_DIR" "Workspace"
  ensure_directory_path "$ARTIFACTS_DIR" "Artifacts"

  if ! confirm_cleanup; then
    fail "Cleanup cancelled by user."
  fi

  stop_pid_if_exists "$WEB_PID_FILE" "web"
  stop_pid_if_exists "$MOBILE_PID_FILE" "mobile"
  stop_backend_stack_if_exists

  log_ok "Cleanup completed successfully."
}

main "$@"