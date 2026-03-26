#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_DIR="$ROOT_DIR/scripts/testing/shared"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/env-check.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/install-deps.sh"

print_missing_group() {
  local title="$1"
  shift
  local missing

  missing="$(collect_missing_commands "$@")"

  if [[ -n "$missing" ]]; then
    log_warn "$title"
    echo "$missing"
    return 0
  fi

  return 1
}

validate_node_runtime() {
  has_command node || fail "Node.js is not installed. Recommended: install via nvm in WSL/Linux."
  has_command npm || fail "npm is not installed. Recommended: install Node.js properly in WSL/Linux."
  has_command npx || fail "npx is not installed. Recommended: install Node.js properly in WSL/Linux."

  local node_path npm_path npx_path
  node_path="$(command -v node)"
  npm_path="$(command -v npm)"
  npx_path="$(command -v npx)"

  log_step "node path: $node_path"
  log_step "npm path:  $npm_path"
  log_step "npx path:  $npx_path"

  if [[ "$node_path" == /mnt/c/* || "$npm_path" == /mnt/c/* || "$npx_path" == /mnt/c/* ]]; then
    fail "Node.js, npm, and npx must be installed inside Linux/WSL environment, not from Windows path."
  fi
}

validate_docker_runtime() {
  has_command docker || fail "Docker is not installed."
  docker compose version >/dev/null 2>&1 || fail "docker compose is not available."
  log_ok "Found command: docker"
  log_ok "Found command: docker compose"
}

main() {
  log_step "Checking local prerequisites..."

  local needs_base_install="0"

  if print_missing_group "Missing base system dependencies:" bash git curl python3; then
    needs_base_install="1"
  fi

  if [[ "$needs_base_install" == "1" ]]; then
    if ask_yes_no "Install missing base dependencies automatically?" "Y"; then
      has_command sudo || fail "sudo is required for automatic installation."
      has_command apt-get || fail "apt-get is required for automatic installation."
      install_linux_base_deps
    else
      fail "Required base dependencies are missing."
    fi
  fi

  print_missing_group "Still missing base dependencies after installation:" bash git curl python3 && \
    fail "Base dependency installation did not complete successfully."

  validate_node_runtime
  validate_docker_runtime

  log_ok "Prerequisites check completed successfully."
}

main "$@"