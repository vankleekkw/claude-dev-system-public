---
name: tune-skills
description: Review accumulated process-feedback (logged by log-feedback) and improve the skills and agents it names. Invoke manually with /tune-skills when you want to close the learning loop — turn open criticisms into concrete edits to skills/agents. Also accepts an optional scope argument (a project name or "global") to limit which log is reviewed.
disable-model-invocation: true
allowed-tools: Read Write Edit Grep Glob Bash(cat *) Bash(ls *)
argument-hint: [project|global]
---

# Tune skills from feedback

Turn logged process-criticism into concrete improvements to the skills and agents that caused it. This is the second half of the learning loop — `log-feedback` captures, `tune-skills` acts. Runs only when Kris invokes it, so skills never change silently.

## Inputs

Read every feedback log unless `$ARGUMENTS` narrows the scope:
- Global: `~/.claude/feedback/log.md`
- Per-project: `<repo>/.claude/feedback/log.md` for each repo Kris works in (check the cwd's repo first; ask before scanning others).

Consider only entries with **`Status: open`**.

## Process

1. **Read** the open entries. Group them by the skill/agent named in each `Adjustment` field.
2. **Look for patterns.** Several entries pointing at the same habit matter more than one-offs — call those out.
3. **Question the tier before patching text.** The default failure mode is patching lines in place instead of asking whether the *structure* is still right. For each target, check against `authoring.md`:
   - **Skill:** is it an index that fans out, or has it grown into a monolith that should split into `references/` nodes? Is it in the repo + `install.sh` (not orphaned in `~/.claude`)?
   - **Agent:** does it sit at the right tier (task / coordination / role)? Is a task agent a bounded leaf (narrow `tools:`, no `Agent`)? Is a bespoke agent even warranted, or does an existing one suffice?
   - **Agent governance** (`plans/agent-governance-charter.md`): does it carry a **Charter block** with tools+scope+**max damage tier**+stop? Is `child.Window ⊆ parent.Window` for every spawn edge (monotonic authority)? Is max tier ≤2 unless an owner-approved T3 target list / T4 gate is declared? Is `Approved:` left blank for Kris (never fill it yourself)? Flag any agent missing/violating these — an unapproved or over-scoped charter is a blocker, not a nit.
   - Only after the boundary is right, draft the line-level edit.
4. For each target skill/agent, **draft a concrete edit**: the exact lines to add/change in its `SKILL.md` (or agent definition), phrased as a standing instruction, kept tight per `authoring.md`. If the fix implies a *new* skill/agent — or a re-tier/split of an existing one — propose its name, description, and body, structured to the same standard.
5. **Present the drafts to Kris for approval before writing.** Human-in-the-loop is the design — do not auto-edit. Show: target file, the criticism(s) it resolves, and the proposed diff.
6. On approval, **apply** the edits, then in the log flip each resolved entry's `Status: open` → `Status: applied <YYYY-MM-DD>` and append a one-line `Applied:` note pointing at what changed.
7. **Report** what changed and what was left open (and why).

## Rules

- **Propose, don't presume.** Every edit is Kris's call.
- **Prefer editing an existing skill** over creating a new one; only propose a new skill/agent when no existing one fits.
- **Hold the authoring standard (`authoring.md`).** ≤200-line indexed nodes, entry-as-index, leaf→source, point-don't-copy. When adding guidance, sharpen or replace an existing line rather than piling on — skill bodies are a recurring token cost.
- **Don't lose signal.** If an entry is real but you can't yet act on it (needs Kris's decision, or more instances to confirm the pattern), leave it `open` and say so.

## Related
- `/log-feedback` — captures the criticisms this skill consumes.
