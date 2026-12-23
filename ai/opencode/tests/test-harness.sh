#!/usr/bin/env bash
# Uses disposable directories only; never installs into the real user's config.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP="$(mktemp -d /tmp/opencode/mentor-harness.XXXXXX)"
trap 'rm -rf "$TEMP"' EXIT
export HOME="$TEMP/home"
export XDG_CONFIG_HOME="$HOME/.config"
TARGET="$XDG_CONFIG_HOME/opencode"
INSTALL="$ROOT/install.sh"

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
expect_failure() {
  if bash "$INSTALL" >"$TEMP/failure.log" 2>&1; then
    fail "expected installer refusal"
  fi
}

bash -n "$INSTALL"
bash "$INSTALL" --dry-run >"$TEMP/dry.log"
[[ ! -e "$HOME" ]] || fail "dry run mutated HOME"
mkdir -p "$HOME/.local/share/opencode/mentor"
printf 'existing human evidence\n' >"$HOME/.local/share/opencode/mentor/skill-profile.md"
bash "$INSTALL" >"$TEMP/install.log"
while IFS= read -r -d '' source; do
  cmp "$source" "$TARGET/${source#"$ROOT/global"/}"
done < <(find "$ROOT/global" -type f -print0)
bash "$INSTALL" >"$TEMP/reinstall.log"
[[ ! -e "$XDG_CONFIG_HOME/opencode-backups" ]] || fail "reinstall made backups"
grep -qx 'existing human evidence' "$HOME/.local/share/opencode/mentor/skill-profile.md"
[[ ! -e "$HOME/.local/share/opencode/mentor/learning-journal.md" ]] ||
  fail "installer created learning state without user request"

mkdir -p "$TARGET/skills/engineering-mentor"
printf 'old automatic mentor\n' >"$TARGET/skills/engineering-mentor/SKILL.md"
printf 'personal command\n' >"$TARGET/commands/personal.md"
bash "$INSTALL" --dry-run >"$TEMP/retire-dry.log"
[[ -f "$TARGET/skills/engineering-mentor/SKILL.md" ]] || fail "dry run retired skill"
bash "$INSTALL" >"$TEMP/retire.log"
[[ ! -e "$TARGET/skills/engineering-mentor/SKILL.md" ]] || fail "old skill still active"
BACKUP="$(find "$XDG_CONFIG_HOME/opencode-backups" -mindepth 1 -maxdepth 1 -type d)"
grep -qx 'old automatic mentor' "$BACKUP/skills/engineering-mentor/SKILL.md"
grep -qx 'personal command' "$TARGET/commands/personal.md"
printf 'customized constitution\n' >"$TARGET/mentor/mentor.md"
bash "$INSTALL" >"$TEMP/update.log"
cmp "$ROOT/global/mentor/mentor.md" "$TARGET/mentor/mentor.md"
grep -Rqx 'customized constitution' "$XDG_CONFIG_HOME/opencode-backups"
grep -qx 'existing human evidence' "$HOME/.local/share/opencode/mentor/skill-profile.md"

printf '{}\n' >"$TARGET/opencode.json"
expect_failure
grep -q 'Existing .*opencode.json found' "$TEMP/failure.log"
rm "$TARGET/opencode.json"
mv "$TARGET/mentor" "$TEMP/saved-mentor"
ln -s "$TEMP/saved-mentor" "$TARGET/mentor"
expect_failure
grep -q 'Refusing symlinked install directory' "$TEMP/failure.log"
rm "$TARGET/mentor"
mv "$TEMP/saved-mentor" "$TARGET/mentor"

# Retirement must reject a symlinked skill parent before moving any contents.
mkdir -p "$TEMP/external"
printf 'external skill\n' >"$TEMP/external/SKILL.md"
rmdir "$TARGET/skills/engineering-mentor"
ln -s "$TEMP/external" "$TARGET/skills/engineering-mentor"
expect_failure
grep -q 'Refusing symlinked install directory' "$TEMP/failure.log"
grep -qx 'external skill' "$TEMP/external/SKILL.md"

python3 "$ROOT/tests/check-mentor.py"
python3 "$ROOT/tests/check-workflow.py"
printf 'PASS: dry run, install, idempotency, state preservation, retirement, backups, symlink rejection\n'
