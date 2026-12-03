---
name: intake
description: Solution space triage for incoming coding requests. Confirms the desired outcome is well defined and evaluates whether the task belongs in code, Claude.ai conversation, or Co-Work. Soft pushback only — surfaces gaps without blocking.
disable-model-invocation: true
---

# Intake — Solution Space Triage

## Purpose

Confirm the outcome is clear and the solution belongs in the right space before any code is written. This is not a gate — it's a calibration step.

---

## Triage Questions

Work through these before proceeding:

**1. Is the outcome well defined?**
- Can you describe the end state in one sentence?
- Do you know what "done" looks like?
- If no — ask one clarifying question, then proceed once answered

**2. Does this belong in code space?**

| Belongs in Code | Better elsewhere |
|---|---|
| Writing, modifying, or debugging files in a project | Brainstorming options or exploring trade-offs → Claude.ai |
| Building a feature, fixing a bug, refactoring | Drafting content, research, explaining concepts → Claude.ai |
| Automating a repeatable process | Delegating an async structured task → Co-Work/Dispatch |
| Analyzing existing code | General Q&A without a specific codebase → Claude.ai |

If the task is better elsewhere, say so once and name the right surface. Then let the user decide.

**3. Is there a planning step needed?**
- More than 2 files affected → recommend `/architect` before implementing
- Unclear system boundaries → recommend `/architect`
- Straightforward, scoped change → proceed directly

---

## Output

After triage, state:
- Confirmed outcome (one sentence)
- Which space it belongs in
- Recommended next skill(s) to load, or proceed directly if clear and scoped
