#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_DIR="$ROOT_DIR/scripts/testing/shared"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/workspace.sh"

BACKEND_REPO="https://github.com/Tyomay1999/decomplex-backend.git"
WEB_REPO="https://github.com/Tyomay1999/decomplex-web-app.git"
MOBILE_REPO="https://github.com/Tyomay1999/decomplex-mobile-app.git"
ADMIN_REPO="https://github.com/Tyomay1999/decomplex-admin-panel.git"

clone_repo() {
  local repo_url="$1"
  local target_dir="$2"
  local label="$3"

  if [[ -d "$target_dir/.git" ]]; then
    log_step "$label already cloned — pulling latest..."
    git -C "$target_dir" pull
    log_ok "$label updated."
    return
  fi

  log_step "Cloning $label..."
  git clone "$repo_url" "$target_dir"
  log_ok "$label cloned."
}

main() {
  log_step "Preparing Decomplex workspace..."

  ensure_workspace_structure

  cd "$REPOS_DIR"

  clone_repo "$BACKEND_REPO" "$REPOS_DIR/backend" "backend"
  clone_repo "$WEB_REPO" "$REPOS_DIR/web-app" "web app"
  clone_repo "$MOBILE_REPO" "$REPOS_DIR/mobile-app" "mobile app"
  clone_repo "$ADMIN_REPO" "$REPOS_DIR/admin-panel" "admin panel"

  log_ok "Clone step completed successfully."
}

main "$@"