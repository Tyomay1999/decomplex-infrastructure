#!/usr/bin/env bash

collect_missing_commands() {
  local missing=()
  local cmd

  for cmd in "$@"; do
    if ! has_command "$cmd"; then
      missing+=("$cmd")
    fi
  done

  if ((${#missing[@]} > 0)); then
    printf '%s\n' "${missing[@]}"
  fi
}

print_env_versions() {
  echo "▶ Environment versions:"
  has_command bash && echo "   bash:    $(bash --version | head -n 1)"
  has_command python3 && echo "   python3: $(python3 --version)"
  has_command node && echo "   node:    $(node -v)"
  has_command npm && echo "   npm:     $(npm -v)"
  has_command npx && echo "   npx:     $(npx --version)"
  has_command curl && echo "   curl:    $(curl --version | head -n 1)"
}