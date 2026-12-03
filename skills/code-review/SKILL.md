---
name: code-review
description: Code review checklist and standards — evaluate a diff, PR, or block of code for correctness, quality, security, and maintainability. Load when reviewing changes or asking for a critique of existing code.
disable-model-invocation: true
---

# Code Review

## Review Order

Work through in this order — stop and flag critical issues before continuing:

### 1. Correctness (must pass)
- Does it do what it's supposed to do?
- Are edge cases handled? (empty input, null/undefined, off-by-one, concurrent access)
- Are error conditions caught and surfaced appropriately?
- Does it handle the failure path, not just the happy path?

### 2. Security (must pass — load `/security` for full detail)
- Any user input flowing into SQL, shell, HTML, or file paths without validation?
- Any secrets or credentials in the diff?
- Any missing authorization checks?
- Any new dependencies introduced? Are they trustworthy and pinned?

### 3. Design
- Does this fit the existing architecture, or does it introduce a new pattern without justification?
- Is responsibility clear — does each piece do one thing?
- Are interfaces clean? Does the caller need to know more than they should?
- Would this be easy to change or extend later?

### 4. Code Quality
- Are names clear without needing comments to explain them?
- Is there duplication that should be extracted?
- Is there abstraction that isn't earning its keep?
- Are there unnecessary side effects?

### 5. Tests
- Are there tests for the new behavior?
- Do the tests verify behavior, or just that code runs?
- Would a failing test catch a real regression?
- Are edge cases tested?

### 6. Readability
- Can you follow the logic without reconstructing context?
- Are there comments explaining *why* something non-obvious is done?
- Is the diff size appropriate — or should this be split?

---

## Feedback Standards

**Severity labels (use consistently):**
- `[blocking]` — must fix before merge; correctness or security issue
- `[suggest]` — improvement worth making; not a blocker
- `[nit]` — style or minor preference; author's call

**Format feedback as:**
> `[severity]` File/line — what the issue is → what to do instead, and why

Don't comment on what the code does — the code shows that. Comment on *why* a change is needed.

---

## What Not to Flag

- Personal style preferences not codified in project standards
- Hypothetical future problems not grounded in actual evidence
- Rewrites of working code that are just "how I would have done it"

A review should make the code better, not just different.
