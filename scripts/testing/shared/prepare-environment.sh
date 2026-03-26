#!/usr/bin/env bash

SHARED_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=/dev/null
source "$SHARED_DIR/common.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/env-check.sh"
# shellcheck source=/dev/null
source "$SHARED_DIR/install-deps.sh"

prepare_base_environment() {
  local missing
  missing="$(collect_missing_commands curl python3)"

  if [[ -n "$missing" ]]; then
    log_warn "Missing base dependencies:"
    echo "$missing"

    if ask_yes_no "Install missing base dependencies automatically?" "Y"; then
      has_command sudo || fail "sudo is required for automatic installation."
      has_command apt-get || fail "apt-get is required for automatic installation."
      install_linux_base_deps
    else
      fail "Missing required base dependencies."
    fi
  fi
}

prepare_node_environment() {
  local missing
  missing="$(collect_missing_commands node npm npx)"

  if [[ -n "$missing" ]]; then
    log_warn "Missing Node.js runtime dependencies:"
    echo "$missing"

    cat <<EOF
Node.js runtime is required but not available.

Recommended for WSL/Linux:
1. Install nvm
2. Install the required Node.js version
3. Re-run this script
EOF
    fail "Node.js runtime is not available."
  fi
}

prepare_playwright_environment() {
  if ask_yes_no "Install Playwright system dependencies?" "N"; then
    install_playwright_linux_deps
  else
    log_warn "Skipping Playwright system dependencies installation."
  fi
}

prepare_common_environment() {
  prepare_base_environment
  prepare_node_environment
  print_env_versions
}