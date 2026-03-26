#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_DIR="$ROOT_DIR/scripts/testing/shared"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/workspace.sh"

cleanup_on_exit() {
  log_step "Final cleanup..."
  FORCE_CLEANUP=1 bash "$ROOT_DIR/scripts/testing/08-cleanup.sh" || true
}

main() {
  trap cleanup_on_exit EXIT

  log_step "Starting full Decomplex Phase 2 E2E orchestration..."

  ensure_workspace_structure

  bash "$ROOT_DIR/scripts/testing/00-check-prerequisites.sh"
  bash "$ROOT_DIR/scripts/testing/01-clone-repos.sh"
  bash "$ROOT_DIR/scripts/testing/02-prepare-env.sh"
  bash "$ROOT_DIR/scripts/testing/03-install-and-check.sh"
  bash "$ROOT_DIR/scripts/testing/04-run-backend-e2e.sh"
  bash "$ROOT_DIR/scripts/testing/05-run-web-e2e.sh"
  bash "$ROOT_DIR/scripts/testing/06-run-admin-e2e.sh"
  bash "$ROOT_DIR/scripts/testing/07-run-mobile-e2e.sh"

  log_ok "Full Decomplex Phase 2 E2E orchestration completed successfully."
}

main "$@"