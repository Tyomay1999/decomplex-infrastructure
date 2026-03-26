#!/usr/bin/env bash

# compute project root safely
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

WORKSPACE_ROOT="$ROOT_DIR/workspace"
WORKSPACE_DIR="$WORKSPACE_ROOT/decomplex"

REPOS_DIR="$WORKSPACE_DIR/repos"
ENV_DIR="$WORKSPACE_DIR/env"
LOGS_DIR="$WORKSPACE_DIR/logs"
REPORTS_DIR="$WORKSPACE_DIR/reports"
ARTIFACTS_DIR="$WORKSPACE_DIR/artifacts"

ensure_directory_path() {
  local dir_path="$1"
  local label="$2"

  if [[ -e "$dir_path" && ! -d "$dir_path" ]]; then
    log_warn "$label path exists but is not a directory. Removing invalid path..."
    rm -f "$dir_path"
  fi

  mkdir -p "$dir_path"
}

ensure_workspace_root() {
  ensure_directory_path "$WORKSPACE_ROOT" "Workspace root"
}

ensure_workspace_structure() {
  ensure_workspace_root
  ensure_directory_path "$WORKSPACE_DIR" "Workspace"
  ensure_directory_path "$REPOS_DIR" "Repos"
  ensure_directory_path "$ENV_DIR" "Env"
  ensure_directory_path "$LOGS_DIR" "Logs"
  ensure_directory_path "$REPORTS_DIR" "Reports"
  ensure_directory_path "$ARTIFACTS_DIR" "Artifacts"
}