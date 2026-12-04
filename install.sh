#!/usr/bin/env bash
# Wire the dev-system into ~/.claude so Claude Code loads it. Idempotent —
# safe to re-run. Canonical files live in this repo. Skills get symlinks
# (dynamic, anti-drift); agent definitions get real COPIES, not symlinks —
# a copy means merging a charter change to main does not make it live by
# itself; re-running this script is the one deliberate activation step
# (see plans/agent-def-copy-not-symlink.md). Run via `/initialize` or directly.
set -euo pipefail
shopt -s nullglob   # an empty skills/ or agents/ glob expands to nothing, not a literal

REPO="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd -P)"   # -P: resolve symlinks to the real (visible) checkout
CLAUDE="$HOME/.claude"
mkdir -p "$CLAUDE/skills" "$CLAUDE/agents" "$CLAUDE/feedback"

echo "Installing dev-system from: $REPO"

# 1. Symlink every skill in the repo — dynamic so a new skill can never be
#    orphaned in ~/.claude (the drift that stranded 9 skills pre-2026-08-21).
for d in "$REPO"/skills/*/; do
  s="$(basename "$d")"
  ln -sfn "$REPO/skills/$s" "$CLAUDE/skills/$s"
  echo "  skill  -> $CLAUDE/skills/$s"
done

# 1b. COPY every real agent in the repo (skip *.template.md — those are
#     authoring scaffolds, not live agents). A copy, not a symlink: this is
#     the governance activation gate (plans/agent-def-copy-not-symlink.md) —
#     editing the repo file does NOT change the live Charter until this
#     script runs again. Write to a sibling temp file and `mv -f` into place
#     (same-dir rename is atomic) rather than rm+cp — the launch-gate treats
#     a missing or truncated def as "ungoverned, allow," so a delete-then-
#     write window on the exact file it trusts is a real bypass/failure risk.
for a in "$REPO"/agents/*.md; do
  case "$a" in *.template.md) continue;; esac
  dest="$CLAUDE/agents/$(basename "$a")"
  tmp="$dest.tmp.$$"
  cp "$a" "$tmp"
  mv -f "$tmp" "$dest"
  echo "  agent  -> $dest (copy)"
done

# 2. Self-heal the initialize bootstrap stub (standalone copy, not a symlink,
#    so it survives even if the repo checkout is removed)
mkdir -p "$CLAUDE/skills/initialize"
cp "$REPO/bootstrap/initialize/SKILL.md" "$CLAUDE/skills/initialize/SKILL.md"
echo "  stub   -> $CLAUDE/skills/initialize/SKILL.md"

# 3. Link the global feedback log into the repo (batch-committed on /tune-skills).
#    Self-heal: a fresh checkout (e.g. the public mirror, which doesn't ship
#    data/) won't have this file yet — create an empty log rather than symlink
#    to nothing.
mkdir -p "$REPO/data/feedback"
[ -f "$REPO/data/feedback/log.md" ] || echo "# Feedback log" > "$REPO/data/feedback/log.md"
ln -sfn "$REPO/data/feedback/log.md" "$CLAUDE/feedback/log.md"
echo "  log    -> $CLAUDE/feedback/log.md"

# 4. Register/repoint the SessionStart hook in ~/.claude/settings.json
SETTINGS="$CLAUDE/settings.json"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
HOOK_CMD="bash $REPO/session-init/session-init.sh"
tmp="$(mktemp)"
jq --arg cmd "$HOOK_CMD" '
  .hooks = (.hooks // {})
  | .hooks.SessionStart = [
      { matcher: "startup|resume",
        hooks: [ { type: "command", command: $cmd, timeout: 10, statusMessage: "Running session initiation" } ] }
    ]
' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  hook   -> SessionStart: $HOOK_CMD"

# 4b. Agent governance: deny WRITES to the live governance files so no agent can
#     self-amplify (see plans/agent-governance-charter.md §5). The sanctioned way
#     to change these is repo-edit + re-run install.sh. Agent .md files under
#     ~/.claude/agents are real COPIES of the repo files (step 1b), not symlinks,
#     so a repo edit alone does not reach the live Charter — re-running this
#     script is the activation step. The repo path itself is deliberately NOT
#     denied: proposing a charter change there (Tier 2, on a branch) is allowed;
#     only the live ~/.claude/ copy is write-protected.
mkdir -p "$REPO/data/audit"
tmp="$(mktemp)"
jq --arg agents "$CLAUDE/agents/**" --arg settings "$CLAUDE/settings.json" --arg claudemd "$CLAUDE/CLAUDE.md" '
  .permissions = (.permissions // {})
  | .permissions.deny = ((.permissions.deny // []) + [
      "Write(\($agents))", "Edit(\($agents))",
      "Write(\($settings))", "Edit(\($settings))",
      "Write(\($claudemd))", "Edit(\($claudemd))"
    ] | unique)
' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  deny   -> live governance files (agents/, settings.json, CLAUDE.md) are write-protected"

# 4c. Allow-list Bash by damage tier so an approved plan runs without nagging:
#     T1 reads (grep/ls/find/…) and T2 reversible-LOCAL git (branch/checkout/add/
#     commit/…) are frictionless. EXCLUDES dual-use / outward / irreversible:
#     sqlite3 (can DELETE), git push + git merge (outward / the pre-merge gate),
#     git reset/rebase (history rewrite) — those still prompt, gating on damage.
tmp="$(mktemp)"
jq '
  .permissions = (.permissions // {})
  | .permissions.allow = ((.permissions.allow // []) + [
      "Bash(grep:*)", "Bash(rg:*)", "Bash(ls:*)", "Bash(find:*)", "Bash(wc:*)",
      "Bash(tree:*)", "Bash(cat:*)", "Bash(head:*)", "Bash(tail:*)",
      "Bash(git log:*)", "Bash(git diff:*)", "Bash(git show:*)",
      "Bash(git status:*)", "Bash(git branch:*)",
      "Bash(git checkout:*)", "Bash(git switch:*)", "Bash(git add:*)",
      "Bash(git stash:*)", "Bash(git restore:*)", "Bash(git commit:*)"
    ] | unique)
' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  allow  -> T1 reads + T2 reversible-local git (push/merge/sqlite3 still gate)"

# 4d. Agent launch-gate + audit (plans/agent-governance-charter.md §4). A PreToolUse
#     hook on the Task/Agent tool that (1) DENIES launch of any governed agent whose
#     Charter `Approved:` line is blank, and (2) appends one audit line per launch.
chmod +x "$REPO/hooks/agent-launch-gate.sh"
GATE_CMD="bash $REPO/hooks/agent-launch-gate.sh"
tmp="$(mktemp)"
jq --arg cmd "$GATE_CMD" '
  .hooks = (.hooks // {})
  | .hooks.PreToolUse = [
      { matcher: "Task|Agent",
        hooks: [ { type: "command", command: $cmd, timeout: 10,
                   statusMessage: "Agent launch-gate" } ] }
    ]
' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  hook   -> PreToolUse launch-gate + audit (Task/Agent)"

# 5. Ensure the continuous-improvement rule is in ~/.claude/CLAUDE.md
CMD_FILE="$CLAUDE/CLAUDE.md"
touch "$CMD_FILE"
if ! grep -q "Continuous Improvement (non-negotiable)" "$CMD_FILE"; then
  printf '\n' >> "$CMD_FILE"
  cat "$REPO/claude-md/continuous-improvement.md" >> "$CMD_FILE"
  echo "  rule   -> appended continuous-improvement rule to CLAUDE.md"
else
  echo "  rule   -> already present in CLAUDE.md"
fi

echo "Done. The session-init routine runs on next launch (open /hooks once if it doesn't)."
