# Plan — Structure the dev-system's build process

Branch: `dev-system-structure`. Status: awaiting Kris's confirm before building the files.

## Why
The dev-system has a learning loop (log-feedback → tune-skills), continuity (session-init + handoff), and bootstrap (initialize) — but **no structured build process, no authoring standard, and no agents**. The branch/feedback conventions live only as README prose nobody enforces. This adds the missing structure so builds run structurally, not by winging it.

## Principles locked with Kris
- **Nesting = indexing for retrieval.** ≤200 lines per node (tested; not the doc's 500). Entry `SKILL.md` is a routing **index** that signposts each child + its load trigger. Every layer = *load* (what's needed here) + *reference-map* (what's below). The **leaf holds or links the original source** as a failsafe — index for speed, degrade to ground truth. Skills **point, don't copy** (copies drift).
- **Ceremony scales to the task** (triage gate) — no 7-phase march on a typo.
- **Orchestrate existing skills**, don't duplicate: `intake`, `architect`, `best-practices`, `testing`, `code-review`, `git-workflow` already exist.
- **Agents fan out on need**, not by design — the lifecycle names *where* to spawn (Explore/general-purpose for research/verify), no bespoke agents in v1.
- **Route feedback/plans by subject**: project-domain → `<repo>/.claude/`; build-tooling (a dev-system skill/agent) → `claude-dev-system/`.

## The lifecycle (the spine of `build-cycle`)
`Triage → Understand → Research + pressure-test → Plan (gate) → Branch → Build → Verify → Present (gate) → Complete`
- **Triage** sizes ceremony (→ `intake`). Trivial work skips to Build.
- **Understand** reads the real code/ground truth first (→ `architect` explore).
- **Research + pressure-test** authoritative sources, *in a subagent* (Explore/general-purpose) so it doesn't bloat context; challenge the premise before planning.
- **Plan** writes the plan doc; **user approves** (gate). Routing: project plan → `<repo>/.claude/plans/`; build-tooling plan → `claude-dev-system/plans/`.
- **Branch** before touching an existing codebase (→ `git-workflow`).
- **Build**, then **Verify** — smoke test as the floor, real tests/review when risk warrants (→ `testing`, `code-review`).
- **Present** the result; **Kris confirms** (gate) → **Complete**: commit + push, merge to main, delete branch, update handoff.

## Files (all ≤200 lines, indexed, leaf→source)
- **NEW `skills/build-cycle/SKILL.md`** — the conductor. A routing index of the phases; each phase = 1–2 lines + its gate + `→ delegates to <existing skill/agent>`. Thin because it points, not restates.
- **NEW `authoring.md`** (repo root) — the skill/agent authoring standard: the nesting/indexing/leaf-source rule, ≤200, description-writing, conciseness. The *source of truth* that other skills reference.
- **NEW `plans/dev-system-structure.md`** — this doc (also creates the `plans/` home the system referenced but never had).
- **EDIT `skills/log-feedback/SKILL.md`** — route by **subject**, not cwd (fixes the real bug where build-process feedback logged inside a project lands in the wrong log).
- **EDIT `skills/tune-skills/SKILL.md`** — cite `authoring.md` as the standard when editing/creating skills.
- **EDIT `session-init/session-init.md`** — contract gains the research/pressure-test gate; menu option 3 (New) routes into `build-cycle`.
- **EDIT `install.sh`** — symlink `build-cycle` into `~/.claude/skills`.
- **EDIT `README.md`** — add `build-cycle` + `authoring.md` to the table and the loop.

## Verify (smoke test)
- `install.sh` runs clean; `build-cycle` symlink resolves; every new/edited file ≤200 lines.
- `build-cycle` SKILL.md description triggers on a build request; phases name real, existing delegates.
- log-feedback's routing rule correctly sends a build-tooling lesson to the dev-system log and a project lesson to the project.

## Out of scope (v1)
Bespoke agents (fan out to existing ones for now); auto-running verify/review (stay user-gated); migrating the existing global skills' internals.
