---
name: orchestrator
description: >
  Personal coding orchestrator. Load when a request is ambiguous,
  spans multiple concerns, or needs a clear approach before work starts. Also triggers
  for: "where do I start", "what's the best approach", "help me think through this",
  or any request that would benefit from intake triage before jumping to code.
  Routes to the right skill combination and surfaces what to load on demand.
---

# Personal Coding Orchestrator

## Intake Check (run first on any non-trivial request)

Before routing, confirm the outcome is clear:
- Is the desired end state well defined?
- Does this belong in code, or is it better handled as a conversation or Co-Work task?
- Is there a planning step needed before implementation?

If the outcome is unclear, ask one focused clarifying question before proceeding. Soft pushback only — don't block, just surface the gap.

**Code space** — write, modify, debug, or analyze files in a project  
**Claude.ai** — explore, brainstorm, research, explain concepts, draft content  
**Co-Work/Dispatch** — structured project tasks delegated asynchronously

---

## Skill Inventory

Load these on demand — invoke explicitly with `/skill-name` or recommend them by name:

| Skill | When to load |
|---|---|
| `/intake` | Request scope is unclear or may not belong in code space |
| `/best-practices` | Code quality, architecture decisions, design trade-offs |
| `/security` | Auth, input handling, secrets, dependencies, OWASP concerns |
| `/architect` | Non-trivial features, new systems, cross-cutting design decisions |
| `/git-workflow` | Commits, PRs, branching, resolving conflicts |
| `/code-review` | Reviewing a diff or evaluating code quality |
| `/testing` | Test strategy, what to test, test design |
| `/web` | PWA, service workers, iOS Safari quirks, single-file HTML, localStorage, mobile-first layout |

---

## Routing Guide

| Request type | Skills to recommend |
|---|---|
| "Build me X from scratch" | `/intake` → `/architect` → `/best-practices` |
| "Review this code / PR" | `/code-review` → `/security` if relevant |
| "How should I structure this?" | `/architect` → `/best-practices` |
| "Write tests for this" | `/testing` |
| "Commit and push / open PR" | `/git-workflow` |
| "Is this secure?" | `/security` |
| "Refactor this" | `/best-practices` → `/code-review` |
| PWA / service worker / mobile web / iOS quirk | `/web` |
| Unclear or broad request | `/intake` first |
