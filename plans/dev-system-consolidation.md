# Plan — Consolidate the feedback backlog + close the governance gaps

**Branch:** `dev-system/consolidate-feedback-governance`. **Status:** awaiting Kris's approval before building.

## Why
Two gaps between how operations are supposed to run and how they're actually running:
1. **`tune-skills` hasn't run since 2026-08-21.** 20 entries logged 2026-08-24→2026-11-28 are still `Status: open` — including two literal *recurrences* of lessons the log already marked "applied" (frozen-UI misdiagnosis: 08-30 → recurred 09-04; approval-batching: escalated three times across one entry before a fix was even proposed). The loop meant to prevent this has stalled.
2. **`.claude/HANDOFF.md` is stale** (dated 2026-08-21, ~3.5 months behind `git log`). Its own "next action" — 3 residual governance gaps (mechanical launch-gate for blank-`Approved`, wire the audit line, resolve symlink=live) plus "teach `update-config`" — is still open. Confirmed: `data/audit/` is an empty directory; the audit line was never wired.

## Triage — the 20 entries, grouped by root habit (done; `tune-skills` process step 1-2)
- **A. Verify discipline — believe the live system, not indirect evidence** (08-30, 09-04 ×2, 09-14 "assuming vs seeing", 09-14 "wrong item type"). Highest priority: this is the one that *recurred* after being marked applied.
- **B. Bulk-operation discipline** (08-25 batching, 08-26 catalog-per-brand, 08-26 exclusion-at-every-stage, 09-14 rate-limit modeling).
- **C. Autonomy/approval envelope** (09-05 spawn-authorization, 09-14 "hung up asking 5 approvals" — already has an escalated fix proposed in the log itself, 10-31 backfill-after-fix norm).
- **D. Research-gate rigor** (09-06 validate-the-path, 09-12 marginal-cost framing, 09-12 semantic-fork-as-question, 09-21 don't-assert-absence ×2, 11-28 match-production-tool-stack).
- **E. Small singles** (08-24 report-at-user-visible-unit, 10-17 pre-launch-copy).

## Execution model — main thread dispatches, sub-agents draft, Kris approves
Per `tune-skills` Rule 5 ("propose, don't presume"): sub-agents **draft** redlines only — nothing touches a live skill/agent file until Kris approves the merged set. The main thread is the coordination/dispatch path: spawn, collect, merge into one review, apply only post-approval. No new permanent agent definitions get created for this — fan out on need (authoring.md), not by design; this is a one-off backlog clear, not a recurring chain (see Open question).

Forks are not used here: model differentiation across clusters requires fresh agents (a fork always inherits the parent's model).

| Agent | Cluster | Model | Why |
|---|---|---|---|
| D1 | A — verify discipline | **opus** | Recurred after being marked applied — needs to diagnose *why* the prior encoding didn't hold, not restate it |
| D2 | B — bulk-op discipline | sonnet | Concrete, well-specified adjustments already stated in the log |
| D3 | C — autonomy envelope | **opus** | Structural addition to build-cycle's plan phase; real judgment on scope of the envelope |
| D4 | D — research-gate rigor | sonnet | Amendments to an existing, already-specified step; low ambiguity |
| D5 | E — small singles | sonnet | Narrow, single-entry, concrete |
| D6 | Governance gaps (launch-gate, audit-line, symlink=live, update-config) | **opus** | Mechanism design against harness capabilities, not text — needs real investigation |

Each D-agent's brief: repo path, the exact entries (by date/title) in its cluster, the target skill/agent file(s) to redline, `authoring.md` as the standard, and **draft-only — do not write to the repo**. Returns: proposed diff text + which entries it resolves + any tier/structure question per `authoring.md` §Self-check.

## Build sequence
1. Branch.
2. Dispatch D1–D6 in parallel.
3. Main thread merges drafts into one review; flags conflicting edits to the same file.
4. **Gate — tune-skills' own approval step:** present the merged drafts to Kris; nothing is written until he approves (per `tune-skills` Rule 5, distinct from the plan-approval gate above).
5. Apply approved edits; flip each resolved entry `Status: open` → `applied <date>` with an `Applied:` note.
6. D6's output: apply directly if mechanical (e.g. a settings/hook snippet); if it needs a real build (new hook, audit writer), spin it into its own follow-up plan rather than force it into this one.
7. Refresh `.claude/HANDOFF.md` to current state — main thread, direct, no agent needed.
8. **Verify:** `install.sh` runs clean; symlinks resolve; every edited file still ≤200 lines; re-scan the log to confirm every touched entry now reads `applied`.
9. **Complete:** commit + push, merge to main, delete branch, `/handoff`.

## Open question (flagging, not deciding)
Should `tune-skills` get a permanent role→coordination→task chain (like code-review's), since this backlog exists *because* manual/infrequent runs don't scale? Recommend deciding after seeing whether D1–D6 earned their keep here — don't pre-build a second agent chain speculatively.

## Out of scope
- Forcing a live end-to-end validation of the code-review chain (do it opportunistically on the next real diff — existing standing rule, unrelated to this backlog).
- Any new permanent agent (see Open question).

## Gates
1. This plan (here). 2. tune-skills' draft-approval step (sequence step 4). 3. Pre-merge confirm (standard).
