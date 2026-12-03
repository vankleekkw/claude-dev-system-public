# Plan — Agent/skill restructure to target architecture

**Status:** ✅ shipped 2026-08-21 (merged to main). Phase 1 + Phase 2 complete. Pending: live effectiveness check of the code-review chain on its first real use.
**Feedback resolved:** global 2026-08-10 "tune-skills defaults to line-edits instead of questioning skill/agent tiering"
**Refs:** [[reference-agent-skill-architecture]] · `authoring.md` · research verdict (claude-code-guide, 2026-08-21)

## Objective
Bring the dev-system to Kris's target architecture: nested fan-out skills (already largely met) + a three-tier agent taxonomy (greenfield), with load-bearing skills brought under version control and guardrails encoded so the shape can't drift back.

## Baseline (from Understand + Research)
- **16 skills, none monolithic** (25–139 lines). Largest is `web` at 139. `authoring.md` already mandates ≤200-line index+`references/` fan-out. → **No de-monolith work needed.**
- **9 skills are orphaned:** architect, best-practices, code-review, git-workflow, intake, orchestrator, security, testing, web live only in `~/.claude/skills`, not in the repo, not in `install.sh`, predate the repo — but the build-cycle spine delegates to them. → **Traceability hole.**
- **0 agents anywhere.** Three-tier taxonomy is 100% greenfield.
- **Harness reality (verified):** custom subagents nest to **3 levels by default** (`CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`); role→coordination→task fits with **zero headroom**. Operating window is enforceable by omitting `Agent` from a task agent's `tools:` (provable leaf). Only final results bubble up; context does not cascade; 3-level nesting is ~N³ contexts. → **Tiers are a vocabulary for when depth is genuinely needed — default shallow, fan out on need.**

## Scope

### Phase 1 — Foundation, hygiene, guardrails (no speculative agents)
1. **Bring the 9 orphan skills under repo management.** Move each into `claude-dev-system/skills/`, add to the `install.sh` symlink loop, `git add`. Triage each first: genuinely a dev-system skill vs. stale/retire. Preserve current content — this is a hygiene move, not a rewrite.
2. **Extend `authoring.md` with the three-tier agent taxonomy** (sharpen the existing "Agents" section, don't bolt on):
   - **Task agent** — single narrow purpose; bounded `tools:` allowlist (the *operating window*); **no `Agent` tool** (enforced leaf); explicit stop conditions; returns an explicit, structured final result (the *traceability* contract, since only the final message bubbles up).
   - **Coordination agent** — manages a set of task agents toward one defined purpose; may use `Agent(name,…)` to restrict which children it spawns; synthesizes their results. Orchestration, not judgment.
   - **Role agent** — holds decision-making guidelines; decides *what* to pursue and delegates down.
   - **Depth caution** — chain fits the 3-level cap with no headroom and costs ~N³ contexts; reserve depth for genuine need. Reconcile with the standing "fan out on need, not by design" line.
3. **Establish the agent home:** add `claude-dev-system/agents/` + a per-tier template (`task.template.md`, `coordination.template.md`, `role.template.md`) with correct frontmatter; add a `~/.claude/agents/` symlink step to `install.sh`.
4. **Encode checkable criteria in `tune-skills`:** is this skill an index or a monolith? does this agent sit at the right tier? is a task agent bounded + a leaf? Add to its Process/Rules.

### Phase 2 — Prove the pattern with ONE real vertical slice
Instantiate a single role→coordination→task chain for a genuine recurring need (Kris picks — see plan message). Build one, verify it runs end-to-end, then replicate later *as need arises* — not a speculative agent zoo.

## Out of scope
- Converting existing skills into agents, or building agents beyond the one Phase-2 slice.
- Agent teams / dynamic workflows (note as future options if scale ever demands >5 parallel or resumable orchestration).
- Any rewrite of skills that are already fine.

## Verification
- **Phase 1:** run `install.sh`; confirm the 9 skills + `agents/` symlinks resolve and skills still load; `git status` shows orphans now tracked; review authoring/tune diffs against `authoring.md`.
- **Phase 2:** actually invoke the built chain on real input via `verify` — observe it runs, the task agent cannot spawn (window holds), and a usable result bubbles up.

## Gates
1. **This plan's approval** (here). 2. **Pre-merge confirm** before merging the branch to main.

## Sequencing
Branch `dev-system/agent-restructure`. Phase 1 first (foundation), then Phase 2 slice. Complete = commit + push + merge + update memory + `/handoff`.
