---
name: best-practices
description: Industry-standard coding principles — SOLID, DRY, YAGNI, KISS, clean code, naming, and architecture trade-offs. Load when evaluating design decisions, code quality, or refactoring approach.
disable-model-invocation: true
---

# Best Practices — Coding Principles

## Core Principles

**SOLID**
- **S** — Single Responsibility: one reason to change per class/module
- **O** — Open/Closed: open for extension, closed for modification
- **L** — Liskov Substitution: subtypes must be substitutable for their base types
- **I** — Interface Segregation: prefer narrow interfaces over fat ones
- **D** — Dependency Inversion: depend on abstractions, not concretions

**DRY** — Don't Repeat Yourself  
Duplication of knowledge, not just code. Two similar lines is fine; two identical *decisions* is not. Extract when the third instance appears, not the second.

**YAGNI** — You Aren't Gonna Need It  
Don't build for hypothetical future requirements. Solve the problem in front of you. Abstractions earn their place when the second use case appears.

**KISS** — Keep It Simple  
The simplest correct solution wins. Complexity is a cost paid on every future read and edit. If you can't explain why it's complex, it's probably too complex.

---

## Clean Code in Practice

**Naming**
- Names should reveal intent — if you need a comment to explain a name, rename it
- Functions: verbs (`calculateTotal`, `fetchUser`) — classes: nouns (`OrderProcessor`)
- Avoid abbreviations except well-established domain terms
- Boolean names: use `is`, `has`, `can` prefixes (`isValid`, `hasPermission`)

**Functions**
- Do one thing — if you need "and" to describe it, split it
- Arguments: 0-2 ideal, 3 acceptable, 4+ needs a parameter object
- No side effects hidden inside a function with an innocent-sounding name

**Structure**
- Keep related code together — the "newspaper principle" (important stuff first)
- Short files win over long ones, but don't split arbitrarily
- Avoid deep nesting — early returns and guard clauses flatten complexity

---

## Architecture Trade-offs

**When to abstract**
- Third instance of the same pattern → extract
- Abstraction hides a genuinely complex decision → worth it
- Abstraction just moves code around → skip it

**When NOT to abstract**
- One use case → inline it
- The abstraction is harder to understand than the duplication → leave it
- You're predicting future requirements → YAGNI

**Composition over inheritance**
- Prefer composing behavior from small focused pieces
- Inheritance for "is-a" relationships only; delegation for "has-a" or "uses-a"

**Boundaries**
- Define clear interfaces at module/service boundaries
- Internal implementation details should not leak across boundaries
- Dependencies should point inward (domain ← application ← infrastructure)

---

## Applied to Code Review

When evaluating code against these principles, call out:
1. The specific principle violated
2. The concrete consequence (not abstract)
3. A targeted fix — not a rewrite

Don't enforce every principle on every review — prioritize by impact.
