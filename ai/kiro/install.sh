#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/global"
TARGET_DIR="${KIRO_HOME:-$HOME/.kiro}"
BACKUP_ROOT="$(dirname "$TARGET_DIR")/$(basename "$TARGET_DIR")-backups"
BACKUP_DIR=""
DRY_RUN=false
WITH_MENTOR=false
# Created only when absent: Kiro itself writes approvals into this file.
USER_PERMISSIONS="settings/permissions.yaml"
# Personal, untracked file (see mcp.json.example). Created only when absent.
USER_MCP="settings/mcp.json"

usage() {
  cat <<'EOF'
Usage: install.sh [--dry-run] [--with-mentor] [--help]

Copy global/ into ${KIRO_HOME:-$HOME/.kiro}.
Changed files are backed up to <kiro dir>-backups/ first; unrelated files are left alone.
settings/permissions.yaml and settings/mcp.json are created only if missing and never overwritten.
The opt-in mentor is refreshed only if already on. --with-mentor turns it on (see mentor/mentor.sh).
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --with-mentor) WITH_MENTOR=true ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$arg" >&2; usage >&2; exit 1 ;;
  esac
done

if [[ ! -d "$SOURCE_DIR" ]]; then
  printf 'Missing source directory: %s\n' "$SOURCE_DIR" >&2
  exit 1
fi

# Do not move/write through managed directory symlinks into a source checkout.
# Check every parent before the first mutation.
check_parent_directories() {
  local parent
  parent="$(dirname "$1")"
  while [[ "$parent" == "$TARGET_DIR" || "$parent" == "$TARGET_DIR/"* ]]; do
    if [[ -L "$parent" ]]; then
      printf 'Refusing symlinked install directory: %s. Reconcile it manually before installing.\n' "$parent" >&2
      return 1
    fi
    parent="$(dirname "$parent")"
  done
}

while IFS= read -r -d '' source; do
  check_parent_directories "$TARGET_DIR/${source#"$SOURCE_DIR"/}"
done < <(find "$SOURCE_DIR" -type f -not -name '.DS_Store' -print0)

printf 'Installing Kiro harness into %s\n' "$TARGET_DIR"

backup_target() {
  local target="$1" relative="$2"
  if [[ -z "$BACKUP_DIR" ]]; then
    mkdir -p "$BACKUP_ROOT"
    BACKUP_DIR="$(mktemp -d "$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S).XXXXXX")"
    printf 'Backups: %s\n' "$BACKUP_DIR"
  fi
  mkdir -p "$BACKUP_DIR/$(dirname "$relative")"
  mv "$target" "$BACKUP_DIR/$relative"
}

PERMISSIONS_NOTE=""

while IFS= read -r -d '' source; do
  relative="${source#"$SOURCE_DIR"/}"
  target="$TARGET_DIR/$relative"

  if [[ -f "$target" && ! -L "$target" ]] && cmp -s "$source" "$target"; then
    printf 'Unchanged: %s\n' "$relative"
    continue
  fi

  if [[ -d "$target" && ! -L "$target" ]]; then
    printf 'Cannot replace directory with file: %s\n' "$target" >&2
    exit 1
  fi

  if [[ "$relative" == "$USER_PERMISSIONS" && ( -e "$target" || -L "$target" ) ]]; then
    PERMISSIONS_NOTE="$target"
    printf 'Kept existing: %s (not overwritten)\n' "$relative"
    continue
  fi

  if [[ "$relative" == "$USER_MCP" && ( -e "$target" || -L "$target" ) ]]; then
    printf 'Kept existing: %s (not overwritten)\n' "$relative"
    continue
  fi

  if [[ "$DRY_RUN" == true ]]; then
    if [[ -e "$target" || -L "$target" ]]; then
      printf 'Would back up and replace: %s\n' "$relative"
    else
      printf 'Would install: %s\n' "$relative"
    fi
    continue
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    backup_target "$target" "$relative"
  fi

  mkdir -p "$(dirname "$target")"
  cp -p "$source" "$target"
  printf 'Installed: %s\n' "$relative"
done < <(find "$SOURCE_DIR" -type f -not -name '.DS_Store' -print0 | sort -z)

if [[ -n "$PERMISSIONS_NOTE" ]]; then
  cat >&2 <<EOF

WARNING: $PERMISSIONS_NOTE already exists and differs from the harness deny floor.
The orchestrator and frontier agents allow all shell commands and rely on that floor
to block sudo, publish/deploy CLIs, destructive git and gh pr merge. Merge the rules
from $SOURCE_DIR/$USER_PERMISSIONS into it manually:
  diff "$PERMISSIONS_NOTE" "$SOURCE_DIR/$USER_PERMISSIONS"
EOF
fi

# The mentor is opt-in: never enable it implicitly, but keep an enabled one current.
MENTOR_SH="$SCRIPT_DIR/mentor/mentor.sh"
MENTOR_STATE="$(KIRO_HOME="$TARGET_DIR" "$MENTOR_SH" status)"
if [[ "$WITH_MENTOR" == true || "$MENTOR_STATE" == Mentor\ ON* ]]; then
  if [[ "$DRY_RUN" == true ]]; then
    printf 'Would enable/refresh mentor\n'
  else
    KIRO_HOME="$TARGET_DIR" "$MENTOR_SH" on
  fi
fi

if [[ "$DRY_RUN" == true ]]; then
  printf 'Dry run complete; no files changed.\n'
else
  printf 'Kiro harness installed successfully.\n'
fi
