#!/usr/bin/env bash
# Toggle the opt-in Kiro mentor. "on" installs the agent;
# "off" removes them so Kiro no longer discovers the mentor. Learning records are
# never touched. Start a new session (or /agent swap) to pick up a change.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIRO_DIR="${KIRO_HOME:-$HOME/.kiro}"
AGENT="$KIRO_DIR/agents/mentor.md"
PROMPT="$KIRO_DIR/prompts/mentor.md" # retired prompt; removed so /mentor cannot run in another agent
REFERENCE="$KIRO_DIR/mentor/knowledge-index.md"
RECORDS="${XDG_DATA_HOME:-$HOME/.local/share}/kiro/mentor"

usage() {
  printf 'Usage: mentor.sh on|off|status\n\n'
  printf '  on      install agent and reference into %s\n' "$KIRO_DIR"
  printf '  off     remove the agent (records in %s are kept)\n' "$RECORDS"
  printf '  status  report whether the mentor is enabled\n'
}

case "${1:-}" in
  on)
    mkdir -p "$KIRO_DIR/agents" "$KIRO_DIR/mentor"
    if [[ -f "$AGENT" ]] && ! cmp -s "$SCRIPT_DIR/agent.md" "$AGENT"; then
      cp -p "$AGENT" "$AGENT.bak"
      printf 'Backed up changed agent to %s\n' "$AGENT.bak"
    fi
    cp -p "$SCRIPT_DIR/agent.md" "$AGENT"
    rm -f "$PROMPT"
    cp -p "$SCRIPT_DIR/reference/knowledge-index.md" "$REFERENCE"
    printf 'Mentor ON. Start with: kiro-cli chat --agent mentor (or the "mentor" zsh function)\n'
    ;;
  off)
    rm -f "$AGENT" "$PROMPT"
    printf 'Mentor OFF. Records kept in %s\n' "$RECORDS"
    ;;
  status)
    if [[ ! -f "$AGENT" ]]; then
      printf 'Mentor OFF\n'
    elif cmp -s "$SCRIPT_DIR/agent.md" "$AGENT"; then
      printf 'Mentor ON\n'
    else
      printf 'Mentor ON (installed agent differs from repo; run "on" to update)\n'
    fi
    ;;
  -h|--help) usage ;;
  *) usage >&2; exit 1 ;;
esac
