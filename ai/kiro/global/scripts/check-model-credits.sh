#!/usr/bin/env bash
# Report Kiro model credit-rate changes once per day.
#
# Runs from a SessionStart hook. Stdout is added to the agent's context, so a change
# is written as an instruction for the agent to tell the user first. No change, an
# already-checked day, or a baseline run prints nothing. Always exits 0 so it can
# never block a session.
#
# Environment overrides (for tests): KIRO_CREDITS_STATE_DIR, KIRO_CREDITS_TODAY,
# KIRO_CREDITS_LIST_JSON_FILE (read this file instead of calling kiro-cli),
# KIRO_CREDITS_AGENTS_DIR.

set -uo pipefail

STATE_DIR="${KIRO_CREDITS_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/kiro}"
AGENTS_DIR="${KIRO_CREDITS_AGENTS_DIR:-${KIRO_HOME:-$HOME/.kiro}/agents}"
TODAY="${KIRO_CREDITS_TODAY:-$(date +%F)}"
SNAPSHOT="$STATE_DIR/model-credits.json"
LAST_CHECK="$STATE_DIR/model-credits.last-check"
LOG="$STATE_DIR/model-credits.log"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOG" 2>/dev/null || true; }

# Hooks receive event JSON on stdin; this script does not use it.
cat >/dev/null 2>&1 || true

command -v jq >/dev/null 2>&1 || exit 0
mkdir -p "$STATE_DIR" 2>/dev/null || exit 0

[[ -f "$LAST_CHECK" && "$(cat "$LAST_CHECK" 2>/dev/null)" == "$TODAY" ]] && exit 0

fail() {
  log "check failed: $1"
  printf '[kiro-model-credits] Could not check model credit rates today (%s). Tell the user in your first reply that the daily credit check failed; it will retry next session.\n' "$1"
  exit 0
}

if [[ -n "${KIRO_CREDITS_LIST_JSON_FILE:-}" ]]; then
  raw="$(cat "$KIRO_CREDITS_LIST_JSON_FILE" 2>/dev/null)" || fail "test input unreadable"
else
  command -v kiro-cli >/dev/null 2>&1 || fail "kiro-cli not on PATH"
  raw="$(perl -e 'alarm 10; exec @ARGV' kiro-cli chat --list-models --format json 2>/dev/null)" \
    || fail "kiro-cli --list-models failed or timed out; are you logged in?"
fi

current="$(printf '%s' "$raw" | jq -c '{
    default_model: .default_model,
    models: (.models | map({(.model_id): .rate_multiplier}) | add)
  }' 2>/dev/null)" || fail "unexpected --list-models output"
[[ -n "$current" && "$current" != "null" && "$(printf '%s' "$current" | jq '.models | length' 2>/dev/null)" -gt 0 ]] \
  || fail "empty model list"

save_snapshot() {
  printf '%s\n' "$current" >"$SNAPSHOT.tmp" && mv "$SNAPSHOT.tmp" "$SNAPSHOT"
  printf '%s\n' "$TODAY" >"$LAST_CHECK"
}

if [[ ! -f "$SNAPSHOT" ]] || ! jq -e '.models' "$SNAPSHOT" >/dev/null 2>&1; then
  save_snapshot
  log "baseline saved"
  exit 0
fi

changes="$(jq -r -n --slurpfile old "$SNAPSHOT" --argjson new "$current" '
  $old[0] as $o
  | ( [ $new.models | keys[] as $k
        | select($o.models[$k] != null and $o.models[$k] != $new.models[$k])
        | "\($k): \($o.models[$k])x -> \($new.models[$k])x credits" ]
    + [ $new.models | keys[] as $k
        | select($o.models[$k] == null)
        | "\($k): newly listed at \($new.models[$k])x credits" ]
    + [ $o.models | keys[] as $k
        | select($new.models[$k] == null)
        | "\($k): no longer listed (was \($o.models[$k])x credits)" ]
    + ( if $o.default_model != $new.default_model
        then ["default model: \($o.default_model) -> \($new.default_model)"] else [] end )
    ) | .[]')"

# Models pinned by installed agents that Kiro no longer offers.
missing=""
if [[ -d "$AGENTS_DIR" ]]; then
  for f in "$AGENTS_DIR"/*.md "$AGENTS_DIR"/*.json; do
    [[ -f "$f" ]] || continue
    case "$f" in
      *.md) m="$(awk 'NR==1 && /^---[ \t]*$/ {fm=1; next} fm && /^---[ \t]*$/ {exit} fm && /^model:/ {sub(/^model:[ \t]*/, ""); gsub(/["\047 \t]/, ""); print; exit}' "$f")" ;;
      *.json) m="$(jq -r '.model // empty' "$f" 2>/dev/null)" ;;
    esac
    [[ -n "${m:-}" && "$m" != "auto" ]] || continue  # "auto" is a routing mode, not a listed model
    if ! printf '%s' "$current" | jq -e --arg m "$m" '.models[$m] != null' >/dev/null; then
      missing+="$(basename "$f") pins model \"$m\", which Kiro no longer lists"$'\n'
    fi
  done
fi

if [[ -n "$changes" || -n "$missing" ]]; then
  {
    printf '[kiro-model-credits] Kiro model credit rates changed since the last daily check. '
    printf 'Begin your first reply by telling the user the following, verbatim, before anything else:\n'
    [[ -n "$changes" ]] && printf '%s\n' "$changes" | sed 's/^/- /'
    [[ -n "$missing" ]] && printf '%s' "$missing" | sed 's/^/- WARNING: /'
  }
  log "reported: $(printf '%s %s' "$changes" "$missing" | tr '\n' ';')"
fi

save_snapshot
exit 0
