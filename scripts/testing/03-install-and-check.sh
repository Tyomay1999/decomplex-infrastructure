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

BACKEND_REPO_DIR="$REPOS_DIR/backend"
WEB_REPO_DIR="$REPOS_DIR/web-app"
ADMIN_REPO_DIR="$REPOS_DIR/admin-panel"
MOBILE_REPO_DIR="$REPOS_DIR/mobile-app"

run_repo_commands() {
  local repo_name="$1"
  local repo_dir="$2"
  shift 2

  require_dir "$repo_dir"

  log_step "Processing $repo_name..."
  cd "$repo_dir"

  require_file "package.json"

  local cmd
  for cmd in "$@"; do
    echo "→ $repo_name: $cmd"
    eval "$cmd"
  done

  log_ok "$repo_name completed successfully."
  echo
}

main() {
  log_step "Running install and quality checks..."

  prepare_common_environment
  require_dir "$REPOS_DIR"

  run_repo_commands "backend" "$BACKEND_REPO_DIR" \
    "npm ci" \
    "npm run lint" \
    "npm run typecheck" \
    "npm test"

  run_repo_commands "web-app" "$WEB_REPO_DIR" \
    "npm ci" \
    "npm run lint" \
    "npm run typecheck" \
    "npm test"

  run_repo_commands "admin-panel" "$ADMIN_REPO_DIR" \
    "npm ci" \
    "npm run lint" \
    "npm run typecheck" \
    "npm run test:run"

  run_repo_commands "mobile-app" "$MOBILE_REPO_DIR" \
    "npm ci" \
    "npm run lint" \
    "npm run typecheck" \
    "npm run test:ci"

  log_ok "Install and quality checks completed successfully."
}

main "$@"