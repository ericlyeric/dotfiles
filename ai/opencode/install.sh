#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/global"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET_DIR="$CONFIG_HOME/opencode"
BACKUP_DIR=""
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: install.sh [--dry-run] [--help]

Copy global/ into ${XDG_CONFIG_HOME:-$HOME/.config}/opencode.
Changed files are backed up; identical and unrelated files are left alone.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$arg" >&2; usage >&2; exit 1 ;;
  esac
done

if [[ ! -d "$SOURCE_DIR" ]]; then
  printf 'Missing source directory: %s\n' "$SOURCE_DIR" >&2
  exit 1
fi

# Avoid ambiguous configuration when both JSON and JSONC would be present.
if [[ -e "$TARGET_DIR/opencode.json" || -L "$TARGET_DIR/opencode.json" ]]; then
  printf 'Existing %s/opencode.json found. Move it aside or merge its settings into global/opencode.jsonc before installing.\n' "$TARGET_DIR" >&2
  exit 1
fi

printf 'Installing OpenCode harness into %s\n' "$TARGET_DIR"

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

  if [[ "$DRY_RUN" == true ]]; then
    if [[ -e "$target" || -L "$target" ]]; then
      printf 'Would back up and replace: %s\n' "$relative"
    else
      printf 'Would install: %s\n' "$relative"
    fi
    continue
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    if [[ -z "$BACKUP_DIR" ]]; then
      mkdir -p "$CONFIG_HOME/opencode-backups"
      BACKUP_DIR="$(mktemp -d "$CONFIG_HOME/opencode-backups/$(date +%Y%m%d-%H%M%S).XXXXXX")"
      printf 'Backups: %s\n' "$BACKUP_DIR"
    fi
    mkdir -p "$BACKUP_DIR/$(dirname "$relative")"
    mv "$target" "$BACKUP_DIR/$relative"
  fi

  mkdir -p "$(dirname "$target")"
  cp -p "$source" "$target"
  printf 'Installed: %s\n' "$relative"
done < <(find "$SOURCE_DIR" -type f -print0)

if [[ "$DRY_RUN" == true ]]; then
  printf 'Dry run complete; no files changed.\n'
else
  printf 'OpenCode harness installed successfully.\n'
fi
