#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_DIR="$ROOT_DIR/scripts/testing/shared"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"

ENV_SOURCE_DIR="$ROOT_DIR/testing/env"
WORKSPACE_DIR="$ROOT_DIR/workspace/decomplex"
REPOS_DIR="$WORKSPACE_DIR/repos"

BACKEND_REPO_DIR="$REPOS_DIR/backend"
WEB_REPO_DIR="$REPOS_DIR/web-app"
ADMIN_REPO_DIR="$REPOS_DIR/admin-panel"
MOBILE_REPO_DIR="$REPOS_DIR/mobile-app"

copy_env() {
  local source_file="$1"
  local target_file="$2"

  require_file "$source_file"
  cp "$source_file" "$target_file"
  log_ok "Copied $(basename "$source_file") -> $target_file"
}

main() {
  log_step "Preparing environment files..."

  require_dir "$ENV_SOURCE_DIR"
  require_dir "$WORKSPACE_DIR"
  require_dir "$REPOS_DIR"

  log_step "Validating cloned repositories..."
  require_dir "$BACKEND_REPO_DIR"
  require_dir "$WEB_REPO_DIR"
  require_dir "$ADMIN_REPO_DIR"
  require_dir "$MOBILE_REPO_DIR"

  log_step "Copying backend env files..."
  copy_env "$ENV_SOURCE_DIR/backend/.env.test" "$BACKEND_REPO_DIR/.env.test"
  copy_env "$ENV_SOURCE_DIR/backend/.env.e2e" "$BACKEND_REPO_DIR/.env.e2e"
  copy_env "$ENV_SOURCE_DIR/backend/.env.e2e.docker" "$BACKEND_REPO_DIR/.env.e2e.docker"

  log_step "Copying web env files..."
  copy_env "$ENV_SOURCE_DIR/web/.env.e2e" "$WEB_REPO_DIR/.env.e2e"
  copy_env "$ENV_SOURCE_DIR/web/.env.local" "$WEB_REPO_DIR/.env.local"

  log_step "Copying admin env files..."
  copy_env "$ENV_SOURCE_DIR/admin/.env.e2e" "$ADMIN_REPO_DIR/.env.e2e"

  log_step "Copying mobile env files..."
  copy_env "$ENV_SOURCE_DIR/mobile/.env.e2e" "$MOBILE_REPO_DIR/.env.e2e"

  log_ok "Environment preparation completed successfully."
}

main "$@"