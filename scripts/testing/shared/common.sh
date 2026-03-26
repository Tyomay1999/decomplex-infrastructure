#!/usr/bin/env bash

fail() {
  echo "❌ $1" >&2
  exit 1
}

log_step() {
  echo "▶ $1"
}

log_ok() {
  echo "✔ $1"
}

log_warn() {
  echo "⚠ $1"
}

has_command() {
  command -v "$1" >/dev/null 2>&1
}

ask_yes_no() {
  local prompt="${1:-Do you want to continue?}"
  local default_answer="${2:-Y}"
  local timeout="${ASK_TIMEOUT_SECONDS:-15}"
  local answer=""

  if [[ "${AUTO_APPROVE:-0}" == "1" ]]; then
    return 0
  fi

  if [[ ! -t 0 ]]; then
    if [[ "$default_answer" =~ ^[Yy]$ ]]; then
      log_warn "Non-interactive shell detected. Assuming 'Yes'."
      return 0
    fi

    log_warn "Non-interactive shell detected. Assuming 'No'."
    return 1
  fi

  if read -r -t "$timeout" -p "$prompt [Y/n]: " answer; then
    answer="${answer:-$default_answer}"
  else
    log_warn "No response received within ${timeout}s. Assuming '${default_answer}'."
    answer="$default_answer"
  fi

  case "$answer" in
    Y|y|Yes|yes) return 0 ;;
    N|n|No|no) return 1 ;;
    *)
      log_warn "Invalid input. Assuming 'No'."
      return 1
      ;;
  esac
}

require_dir() {
  local dir="$1"
  [[ -d "$dir" ]] || fail "Directory not found: $dir"
}

require_file() {
  local file="$1"
  [[ -f "$file" ]] || fail "File not found: $file"
}