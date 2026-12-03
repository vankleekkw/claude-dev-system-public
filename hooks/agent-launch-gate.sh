#!/usr/bin/env bash
# PreToolUse hook for the Task/Agent tool. Two jobs:
#   1. GATE  — refuse to launch any GOVERNED agent whose Charter `Approved:` line is blank.
#   2. AUDIT — append one line per launch to data/audit/agent-runs.log  (see plans/agent-governance-charter.md).
# Registered by install.sh as a PreToolUse hook, matcher "Task|Agent".
# Built-in agents (general-purpose, Explore, Plan, fork, claude, …) have no repo
# .md and no charter -> out of scope -> allowed through untouched.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd -P)"
AGENTS_DIR="$HOME/.claude/agents"          # real copies written by install.sh step 1b — a repo edit is not live until install.sh re-runs
AUDIT_LOG="$REPO/data/audit/agent-runs.log"

payload="$(cat)"
agent="$(jq -r '.tool_input.subagent_type // empty' <<<"$payload")"
[ -n "$agent" ] || { echo '{}'; exit 0; }   # no named subagent -> nothing to gate

def="$AGENTS_DIR/$agent.md"
[ -f "$def" ] || { echo '{}'; exit 0; }      # not a governed agent -> allow

# Only enforce on files that actually carry a Charter block.
grep -q '^## Charter' "$def" || { echo '{}'; exit 0; }

approved="$(grep -m1 -E '^Approved:' "$def" | sed -E 's/^Approved:[[:space:]]*//')"

# Unapproved == empty OR still the placeholder "<BLANK …>" / "<…>".
if [ -z "$approved" ] || printf '%s' "$approved" | grep -q '^<'; then
  jq -n --arg a "$agent" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason:
        ("Agent " + $a + " has a blank Charter Approved: line and cannot launch. " +
         "Kris must sign it by hand (Approved: \"Kris — YYYY-MM-DD\") in " +
         "agents/" + $a + ".md. See plans/agent-governance-charter.md §4.")
    }
  }'
  exit 0
fi

# Approved -> emit one audit line, then allow (empty object = no decision override).
ts="$(date -u +%FT%TZ)"
tier="$(grep -m1 -E '^[[:space:]]*Max tier:' "$def" | sed -E 's/.*Max tier:[[:space:]]*//' | tr -d '\n')"
inputs="$(jq -rc '.tool_input | {description, subagent_type, isolation}' <<<"$payload" 2>/dev/null || echo '{}')"
mkdir -p "$(dirname "$AUDIT_LOG")"
printf '%s\tagent=%s\tapproved_by=%s\tdeclared_max_tier=%s\tinputs=%s\n' \
  "$ts" "$agent" "$approved" "$tier" "$inputs" >> "$AUDIT_LOG"

echo '{}'
exit 0
