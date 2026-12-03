---
name: handoff
description: Write or update the project handoff note so the next session's initiation routine can resume with context. Invoke with /handoff when wrapping up work, switching tasks, or when Kris says to hand off, wrap up, or save state. Also worth offering proactively before a session is likely to end with meaningful work left.
allowed-tools: Read Write Edit Bash(mkdir *)
---

# Update the handoff

Capture where we left off so the next launch resumes with context instead of cold. The SessionStart routine reads this file.

## Location
`<repo>/.claude/HANDOFF.md` for the current project (mkdir `.claude/` if needed). One handoff per repo; overwrite it — it reflects *current* state, not a history (that's the plan doc's job).

## Format
Keep it short and current:

```markdown
# Handoff — <project>

Updated <YYYY-MM-DD>.

## Where we left off
<2–4 lines: what was just done, enough to reconstruct the mental state>

## Next action
<the single most important next step, concrete enough to act on immediately>

## Watch out for
<gotchas, decisions locked, traps — pull from open feedback and hard-won lessons>
```

## Rules
- **Overwrite, don't append.** Stale handoff is worse than none.
- **One next action.** If several, name the top one and point at the plan doc for the rest.
- **Pull "watch out for" from real lessons** — open feedback entries and decisions locked this session.
- Set the date to today. Confirm in one line where it was written.
