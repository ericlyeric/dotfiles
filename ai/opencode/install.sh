#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/global"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET_DIR="$CONFIG_HOME/opencode"
BACKUP_DIR=""
DRY_RUN=false
# Retire the former globally discovered mentoring skill: mentoring is opt-in now.
RETIRED_FILES=(commands/route.md commands/review-app.md skills/engineering-mentor/SKILL.md)

usage() {
  cat <<'EOF'
Usage: install.sh [--dry-run] [--help]

Copy global/ into ${XDG_CONFIG_HOME:-$HOME/.config}/opencode.
Changed and retired harness files are backed up; unrelated files are left alone.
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

# Do not move/write through managed directory symlinks into a source checkout.
# Check every parent before the first mutation, including nested skill directories.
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

for relative in "${RETIRED_FILES[@]}"; do
  check_parent_directories "$TARGET_DIR/$relative"
done
while IFS= read -r -d '' source; do
  check_parent_directories "$TARGET_DIR/${source#"$SOURCE_DIR"/}"
done < <(find "$SOURCE_DIR" -type f -print0)

printf 'Installing OpenCode harness into %s\n' "$TARGET_DIR"

backup_target() {
  local target="$1" relative="$2"
  if [[ -z "$BACKUP_DIR" ]]; then
    mkdir -p "$CONFIG_HOME/opencode-backups"
    BACKUP_DIR="$(mktemp -d "$CONFIG_HOME/opencode-backups/$(date +%Y%m%d-%H%M%S).XXXXXX")"
    printf 'Backups: %s\n' "$BACKUP_DIR"
  fi
  mkdir -p "$BACKUP_DIR/$(dirname "$relative")"
  mv "$target" "$BACKUP_DIR/$relative"
}

# Explicit retired paths only: never prune arbitrary user-defined agents/commands.
# Inline local/frontier/verifier definitions disappear with the replaced config.
for relative in "${RETIRED_FILES[@]}"; do
  target="$TARGET_DIR/$relative"
  if [[ ! -e "$target" && ! -L "$target" ]]; then
    continue
  fi
  if [[ -d "$target" && ! -L "$target" ]]; then
    printf 'Cannot retire directory as a file: %s\n' "$target" >&2
    exit 1
  fi
  if [[ "$DRY_RUN" == true ]]; then
    printf 'Would back up and retire: %s\n' "$relative"
  else
    backup_target "$target" "$relative"
    printf 'Retired: %s\n' "$relative"
  fi
done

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
    backup_target "$target" "$relative"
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
