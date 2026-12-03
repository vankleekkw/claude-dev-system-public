---
name: log-feedback
description: Capture Kris's criticism or correction of HOW you worked (process, approach, judgment — not a code bug) into a durable feedback log so it can improve skills and agents later. Use whenever Kris expresses that your process was wrong, inefficient, or could be better — e.g. "you're winging it", "why didn't you just", "you missed", "stop doing X", "I'd prefer you", or any dissatisfaction with your method rather than the code.
allowed-tools: Read Write Edit Bash(mkdir *)
---

# Log process feedback

Kris has criticized or corrected **how you worked**. Capture it before continuing the task, so the lesson is not lost when this session ends. This is for *process/approach/judgment* feedback — not code bugs (those get fixed in code, not logged here).

## Where the log lives — route by SUBJECT, not just cwd

Ask what the lesson is *about*:
- **About this project** (its code, domain, conventions) → `<repo>/.claude/feedback/log.md`.
- **About how you build** (a dev-system skill/agent, or the process itself) → the dev-system global log `~/.claude/feedback/log.md`, **even when cwd is a project**. This is the common miss: a build-process lesson logged from inside a project belongs in the global log, not the project's.

Tie-break: if the `Adjustment` names a *dev-system* skill/agent (build-cycle, log-feedback, tune-skills, handoff, session-init, authoring), it's global. If it names a *project* skill or the project's code, it's the project log. Create the file with a `# Feedback log` header if missing; `mkdir -p` the `.claude/feedback/` dir as needed.

## Entry format

Append one entry, newest at the bottom:

```markdown
## <YYYY-MM-DD> — <short title of the lesson>
- **Project:** <repo name, or "global">
- **Active skill/agent:** <which skill or agent was driving, or "base" if none>
- **What I did:** <the behavior being criticized, 1–2 lines>
- **Criticism:** <Kris's words, quoted or closely paraphrased>
- **Root cause:** <why it happened — the underlying habit or gap>
- **Adjustment:** <the concrete change, and WHICH skill/agent/instruction should carry it>
- **Status:** open
```

Set the date from today. Keep each field tight — this is a signal store, not a journal.

## Rules

1. **Log first, then continue.** Write the entry before you resume the work you were criticized on. One quick capture, then carry on — do not derail the task.
2. **Name the target.** The `Adjustment` field must say *which* skill, agent, or standing instruction should change. If none exists yet, say what should be created. This is what `tune-skills` acts on.
3. **Do not fix the skill now.** Capturing ≠ tuning. `/tune-skills` reviews open entries later and applies edits with Kris's approval. Just log.
4. **Deduplicate.** If an open entry already covers this lesson, sharpen that entry instead of adding a near-duplicate.
5. **Confirm briefly.** After logging, tell Kris in one line that it's captured and where, then return to the task.

## Related
- `/tune-skills` — reviews open entries and improves the skills/agents they name.
