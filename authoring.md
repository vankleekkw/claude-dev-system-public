# Authoring standard — skills & agents

The rules for writing any skill or agent in this system. `tune-skills` and `build-cycle` cite this as the source. Written to be an example of itself.

## Nesting is indexing for retrieval
Structure content as a tree you can navigate blind — not a document you read linearly. The goal is to reach the exact context needed without loading the bloat around it (a router / neural-net traversal, not a scroll).

- **≤200 lines per node.** Tested house rule — hold it even where the platform allows more. Revisit when models change.
- **The entry (`SKILL.md`) is a routing index, not a container.** Its job is to *signpost*: name each child, say what's in it, and give the trigger for when to descend. It's always in context once loaded, so every line is a recurring cost — keep it a map.
- **Every layer = load + reference-map.** The *load* is what you need at this level; the *reference-map* names what lives below and when to go there.
- **The leaf holds or links the original source.** The deepest node is (or directly points to) ground truth — the real code file, the captured doc, the API spec, the existing skill. Failsafe: when the index is thin, stale, or looks wrong, drop straight to the source and it arbitrates.
- **Point, don't copy.** Reference `backend/services/x.py` or another skill; don't paste its contents — copies drift out of sync. Copying is the staleness bug.
- **Nest for efficiency, not for its own sake.** More layers are fine when the index at each level is sharp enough to navigate. The failure mode isn't depth — it's a layer whose index doesn't tell you where to go, forcing a linear read.

## Body: say what to do
- State the action, not the narration of how or why. Conciseness is the same test as CLAUDE.md — signal, no filler.
- Prefer editing/sharpening an existing line over piling on a new one.
- When guidance is really project detail, push it to a reference node and link it.

## Frontmatter
- **`description`** is how the model decides to load the skill — write it for retrieval: what it does + the concrete triggers ("Load when …"). This is the index entry the model sees before anything loads; make it earn the load.
- `disable-model-invocation: true` for skills that should run only when Kris invokes them (longer/irreversible checks). Omit to let the model auto-load when relevant.
- `allowed-tools` — restrict only when the skill should never touch certain tools; otherwise leave open.

## Agents
- **Fan out on need, not by design.** Reach for an existing agent (Explore, general-purpose, Plan) when a task benefits from parallel or context-isolating work. Don't pre-wire bespoke agents for hypothetical needs. The tiers below are a *vocabulary for when a bespoke agent is warranted* — not a mandate to route work through three hops.
- An agent's brief follows the same index-and-source rule: point it at the ground-truth files, don't paste them.

### Three tiers (templates in `agents/*.template.md` — the source)
- **Task** (leaf) — one narrow job. A bounded `tools:` allowlist is its *operating window*; **never grant `Agent`** so it provably can't spawn. Explicit stop conditions + a structured return (only the final message bubbles up, so the return *is* the traceability).
- **Coordination** — manages a fixed set of task agents toward one purpose. `Agent(name,…)` whitelists its children. Orchestration, not judgment; synthesizes results.
- **Role** — holds decision-making guidelines; decides *what* to pursue and delegates down. Returns decision + rationale + evidence.

### Depth is capped — reserve it
The harness nests **3 levels by default** (`CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`); role→coordination→task fits with **zero headroom**, and each level is its own context (~N× tokens, no cascade down). So: default shallow, add a tier only when the work genuinely needs it. Verify a chain runs end-to-end before trusting it.

### Governance — every agent carries an owner-approved charter
Full rule + Charter block: **`plans/agent-governance-charter.md`** (the source). The non-negotiables:
- **Operating window = tools + scope + max damage tier + stop conditions** — not just a tool list. An *unexpected permission prompt means the window was mis-drawn*, not a security event.
- **Gate by damage, not capability** (four-tier blast-radius model): **T1 read / T2 reversible-write-on-a-branch → autonomous**; **T3 outward** (send/push/network) → **hard target allowlist, no wandering**; **T4 irreversible/costly** (delete/deploy/buy/merge/execute) → **always escalate to Kris**. Reversibility is engineerable — writing on a branch isn't damage.
- **Monotonic authority.** A parent may delegate only a **subset** of its own window (`child.Window ⊆ parent.Window`); never widen. Only Kris grants or increases authority. No agent authors or widens its own window.
- **Charter required, owner-approved.** Every agent definition carries the Charter block with a **blank `Approved:` line only Kris fills — blank blocks launch.** Agents may *propose* charter changes on a branch but are deny-write on live `~/.claude/` config; a widening reaches the running system only via Kris's approved merge + `install.sh`.

## Self-check before committing a skill/agent
- Entry ≤200 lines and reads as an index? Each child named with a trigger? Leaf reaches real source? Description earns its load? Nothing copied that should be pointed to?
- **Agent:** carries a Charter block? Window states tools+scope+max-tier+stop? `child.Window ⊆ parent.Window`? Max tier ≤2 unless an owner-approved T3 target list / T4 gate is declared? `Approved:` left blank for Kris?
