#!/usr/bin/env bash
# Disposable directories only; never touches the real ~/.kiro.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP="$(mktemp -d)"
trap 'rm -rf "$TEMP"' EXIT
export HOME="$TEMP/home" KIRO_HOME="$TEMP/home/.kiro" XDG_DATA_HOME="$TEMP/data"
M="$ROOT/mentor.sh"
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

bash -n "$M"
[[ "$("$M" status)" == "Mentor OFF" ]] || fail "initial status"
"$M" bogus >/dev/null 2>&1 && fail "bad arg accepted"

"$M" on >/dev/null
[[ "$("$M" status)" == "Mentor ON" ]] || fail "status after on"
cmp "$ROOT/agent.md" "$KIRO_HOME/agents/mentor.md"
[[ ! -e "$KIRO_HOME/prompts/mentor.md" ]] || fail "prompt installed"
cmp "$ROOT/reference/knowledge-index.md" "$KIRO_HOME/mentor/knowledge-index.md"
"$M" on >/dev/null
[[ ! -e "$KIRO_HOME/agents/mentor.md.bak" ]] || fail "idempotent on made a backup"

mkdir -p "$XDG_DATA_HOME/kiro/mentor"
printf 'evidence\n' >"$XDG_DATA_HOME/kiro/mentor/learning-journal.md"
printf 'other agent\n' >"$KIRO_HOME/agents/orchestrator.md"
"$M" off >/dev/null
[[ "$("$M" status)" == "Mentor OFF" ]] || fail "status after off"
[[ ! -e "$KIRO_HOME/agents/mentor.md" ]] || fail "files remain"
grep -qx evidence "$XDG_DATA_HOME/kiro/mentor/learning-journal.md" || fail "records touched"
[[ -f "$KIRO_HOME/agents/orchestrator.md" ]] || fail "unrelated agent removed"
"$M" off >/dev/null || fail "off not idempotent"

# Locally edited installed agent is backed up, not silently lost.
"$M" on >/dev/null
printf 'local edit\n' >>"$KIRO_HOME/agents/mentor.md"
"$M" on >/dev/null
grep -q 'local edit' "$KIRO_HOME/agents/mentor.md.bak" || fail "edit not backed up"

# Agent safety invariants.
grep -qx '  - write' "$ROOT/agent.md"
! grep -Eqx '  - (shell|subagent.*)' "$ROOT/agent.md" || fail "agent gained shell/subagent"
printf 'PASS\n'
