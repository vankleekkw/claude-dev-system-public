#!/usr/bin/env bash
# SessionStart hook: emits the initiation routine + live project state so Claude
# runs a consistent startup every launch. Output goes to stdout -> session context.
set -uo pipefail

ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
# Walk up to a git repo root if there is one, so state is found from subdirs.
d="$ROOT"
while [ "$d" != "/" ]; do
  if [ -d "$d/.git" ]; then ROOT="$d"; break; fi
  d="$(dirname "$d")"
done
PROJECT="$(basename "$ROOT")"

GLOBAL_LOG="$HOME/.claude/feedback/log.md"
PROJ_LOG="$ROOT/.claude/feedback/log.md"
HANDOFF="$ROOT/.claude/HANDOFF.md"
PLANS="$ROOT/.claude/plans"

count_open() { if [ -f "$1" ]; then grep -c '^- \*\*Status:\*\* open' "$1" 2>/dev/null || echo 0; else echo 0; fi; }
G_OPEN="$(count_open "$GLOBAL_LOG")"
P_OPEN="$(count_open "$PROJ_LOG")"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
echo "=== SESSION INITIATION (run this first) ==="
if [ -f "$SCRIPT_DIR/session-init.md" ]; then cat "$SCRIPT_DIR/session-init.md"; fi

echo
echo "## Live state"
echo "- Project: ${PROJECT}  (${ROOT})"
echo "- Open feedback entries: global=${G_OPEN}, project=${P_OPEN}"

if [ -f "$HANDOFF" ]; then
  echo "- Handoff (${HANDOFF}):"
  sed 's/^/    /' "$HANDOFF"
else
  echo "- Handoff: none for this project yet"
fi

if [ -d "$PLANS" ]; then
  echo "- Plan docs in ${PLANS}:"
  for f in "$PLANS"/*.md; do [ -e "$f" ] && echo "    - $(basename "$f")"; done
fi

exit 0
