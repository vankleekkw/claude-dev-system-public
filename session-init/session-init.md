# Session Initiation Routine

Run this as your FIRST action on every launch, before other work. Keep it tight — orient, don't monologue.

1. **Orient** — state which project we're in (see Live state below).
2. **Standing context** — read the Handoff and the open-feedback counts below. If an active plan doc exists, skim its "Next steps".
3. **Re-establish the contract** (every launch — this is what makes it hold):
   - Log process criticism FIRST via `/log-feedback` before responding to its substance.
   - Non-trivial work runs the `build-cycle`: understand → **research + pressure-test the premise** → plan (Kris approves) → branch → build → verify → present (Kris confirms) → complete. Read the code and challenge the design — even Kris's — before building.
   - Agents fan out on need, not by design.
   - Ask **one decision at a time** — never a batch of questions; sequence by dependency and surface only the next. (AskUserQuestion included.)
4. **Where we left off** — one line summarizing the handoff's next action.
5. **Present the menu** and stop for direction.

## Menu

Present as a short numbered shell. Recommend option 1 unless the state says otherwise:

```
What next?
  1. Continue — <next action from the handoff/plan>
  2. Improve the system — apply open feedback / fix tooling (/tune-skills, hooks, skills)
  3. New — a new task (describe it; non-trivial work runs the build-cycle)
```

If there are open feedback entries, show the count next to option 2. Then wait — do not start work until Kris chooses.
