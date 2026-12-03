# Plan — close the "symlink=live" governance hole

**Resolves:** the last residual gap from `plans/agent-governance-charter.md` §5 / the 2026-12-03 handoff.

## Finding (sharper than the handoff's framing)
Confirmed by reading `hooks/agent-launch-gate.sh`: the `Approved:` check `grep`s `$def` fresh on
every `Task`/`Agent` call — it is **not cached per session**. Because `~/.claude/agents/*.md` are
symlinks (`install.sh` step 1b, `ln -sfn`) into `claude-dev-system/agents/*.md`, and that repo path
is **not** on the deny-list (only `~/.claude/agents/**` is — by design, so agents can *propose*
charter edits on a branch), a self-forged `Approved:` line in the repo file is live the instant the
file changes — no restart needed, and no `install.sh` re-run needed. `merge to main` alone (the
Tier-4 gate) already activates it, because the "live" file *is* the repo file. §5's claim that
"merge + `install.sh`" together are what activate a widening is false today — `install.sh` adds
nothing for agents once the symlink exists.

## Approach
Switch `~/.claude/agents/*.md` from symlinks to **copies**, written only by `install.sh`. Skills
stay symlinked (no `Approved:` concept to protect; anti-drift was the reason they're dynamic).
This makes re-running `install.sh` a real, separate, deliberate activation step — merging a charter
change to `main` no longer makes it live by itself.

1. `install.sh` step 1b: `rm -f` the target then `cp` instead of `ln -sfn`, so a stale symlink from
   a prior run is replaced with a real file (cp onto an existing symlink would otherwise write
   through it).
2. Rewrite the file's header comment (currently "canonical files live in this repo; `~/.claude`
   gets symlinks... only") and the step 4b comment block to say agents are copies, skills/log stay
   symlinked.
3. Fix the now-corrected claim in three places: `plans/agent-governance-charter.md` §5 enforcement
   bullet, `authoring.md`'s one-line restatement of it (~line 42), and bump the charter's `Status`
   line to mark `symlink=live` resolved instead of a residual.
4. No change needed to `hooks/agent-launch-gate.sh` — it already reads `$HOME/.claude/agents`,
   which will just contain real files instead of symlinks.

## Files
- `install.sh` (step 1b + header comment + step 4b comment)
- `plans/agent-governance-charter.md` (§5, Status line)
- `authoring.md` (~line 42)
- `README.md` / `bootstrap/initialize/SKILL.md` — only if their general "symlinks only" phrasing
  needs a one-clause carve-out for agents; check while editing, keep minimal.

## Verification
1. Run `install.sh`, confirm via `ls -la ~/.claude/agents` that the 5 agent files are now regular
   files, not symlinks (`l` bit gone).
2. Edit the repo's `agents/task-review-correctness.md` (trivial whitespace or comment change, then
   revert), confirm the live copy in `~/.claude/agents` does **not** change until `install.sh` runs
   again — this is the behavior the whole fix is for.
3. Re-run `install.sh`, confirm the live copy now picks up the change (idempotent, no errors) and
   that the deny-list (`jq '.permissions.deny'`) still contains the agents/settings/CLAUDE.md
   entries.
4. Re-run the launch-gate smoke test (spawn `task-review-correctness`, still unapproved) — confirm
   it's still denied, proving the gate logic is unaffected by copy vs. symlink.

## Out of scope
- Approving any of the 5 code-review agents (still Kris's hand-signed call, separate from this).
- The `update-config` governance gap (separate build-cycle, not this one).
- Making skills copies — explicitly staying symlinked.

## Autonomy envelope
1. **Run without checking back:** edit `install.sh`/docs on a branch, run `install.sh` locally,
   run the verification steps above (including the trivial edit+revert test file), commit.
2. **Hard stops:** merging the branch to `main` (pre-merge confirm, per build-cycle standing rule).
   No deploy, no deletion, no new user-facing semantics here — nothing else gates.
3. **Cadence:** one summary at completion (build-cycle Step 7), not per edit.
