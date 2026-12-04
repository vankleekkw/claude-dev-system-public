# claude-dev-system

A standalone Claude Code agent-governance and build-cycle framework: a set of skills,
agent definitions, and an authoring standard for running structured, multi-agent
development work in [Claude Code](https://claude.com/claude-code) safely and
repeatably.

Two things live here:

1. **A build lifecycle** (`skills/build-cycle/`) — triage → understand → research +
   pressure-test → plan → branch → build → verify → present → complete — that
   orchestrates the other skills instead of leaving each change ad hoc.
2. **An agent-tier governance model** (`plans/agent-governance-charter.md`) — a
   four-tier blast-radius model (read / reversible write / outward action /
   irreversible) and a Charter block every agent definition must carry, so autonomy is
   granted by *damage potential*, not by convenience, and authority can only shrink as
   it's delegated down a chain, never grow.

## What's in here

| Path | Purpose |
|---|---|
| `skills/build-cycle/` | The build lifecycle — triage → understand → research + pressure-test → plan → branch → build → verify → present → complete |
| `skills/architect/` | Design/architecture pass for non-trivial changes |
| `skills/best-practices/` | Baseline engineering conventions applied across builds |
| `skills/code-review/` | Review a diff for correctness, security, and quality |
| `skills/git-workflow/` | Branch/commit/merge conventions used by the build cycle |
| `skills/handoff/` | Write a handoff note so the next session resumes with context |
| `skills/intake/` | Triage a request before committing to a build approach |
| `skills/log-feedback/` | Capture process criticism (how work was done, not a code bug) to a durable log |
| `skills/orchestrator/` | Routes an ambiguous or multi-concern request to the right skill combination |
| `skills/security/` | Security-focused review pass |
| `skills/testing/` | Testing conventions and verification approach |
| `skills/tune-skills/` | Turn logged feedback into concrete edits to skills and agents |
| `skills/web/` | Web/PWA development patterns |
| `agents/` | Agent definitions at three tiers — task (single job), coordination (fans out task agents), role (sets judgment/bar, delegates to coordination) — plus `.template.md` starting points for each tier |
| `authoring.md` | Skill/agent authoring standard — nesting-as-indexing, ≤200-line nodes, leaf→source, point-don't-copy |
| `plans/` | Governance charter and the design history behind this repo's structure (restructure rationale, copy-vs-symlink decision, consolidation notes) |
| `hooks/agent-launch-gate.sh` | Mechanical gate + audit-line writer invoked before an agent launches |
| `session-init/` | The SessionStart routine (`session-init.md`) + the hook script that emits it with live state |
| `settings/session-start-hook.json` | Reference snippet for wiring the SessionStart hook |
| `claude-md/continuous-improvement.md` | The always-loaded rule that triggers `log-feedback` on process criticism |
| `install.sh` | Idempotent wiring: symlinks skills, copies agent definitions (governance activation gate), registers hooks, ensures the continuous-improvement rule |
| `bootstrap/initialize/SKILL.md` | The `/initialize` stub that clones this repo and runs `install.sh` |

## Install on a machine

The only permanent local file is the `initialize` stub. To bootstrap from scratch:

```bash
mkdir -p ~/.claude/skills/initialize
curl -fsSL https://raw.githubusercontent.com/vankleekkw/claude-dev-system-public/main/bootstrap/initialize/SKILL.md \
  -o ~/.claude/skills/initialize/SKILL.md
```

Then in Claude Code, type **`/initialize`** — it clones this repo to
`~/GitHub/claude-dev-system-public/` (visible, browsable like any other project),
symlinks `~/.claude/dev-system` to it for back-compat, and runs `install.sh`. Re-run
`/initialize` anytime to refresh.

## The governance model, in brief

Every agent definition carries a Charter block: tier (task / coordination / role),
purpose, an explicit window (tools, scope, max damage tier, and — for outward actions —
an allowlist of targets), what inputs a parent may pass it, and a `Approved:` line a
human must fill in by hand before the agent can be launched. The core invariant:
**a parent may delegate to a child only a subset of its own approved window — never
more.** Gating is by an action's blast radius (read, reversible write, outward action,
irreversible), not by which agent is asking. See `plans/agent-governance-charter.md`
for the full model and `agents/*.template.md` for the Charter block shape.

## The loop

```
launch        → session-init (orient, contract, handoff, next-action menu)
build         → build-cycle (triage → understand → research → plan → branch → build → verify → present → complete)
criticism     → log-feedback → a feedback log (routed by subject)
tune-skills   → edits the skills/agents the feedback names
wrap up       → handoff → next launch resumes with context
```

## Working agreement encoded here

- Build cycle (`skills/build-cycle/`): `branch → develop → test → confirm → commit + push → merge to main → delete branch`. Two gates always: plan-approval and pre-merge.
- Ceiling/judgment calls stay human-in-the-loop; agents fan out on need, not by design.
- Authority only shrinks down a delegation chain — a child agent's window is always a subset of its parent's, never wider.
