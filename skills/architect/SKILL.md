---
name: architect
description: Design-first workflow for non-trivial features and systems — explore, plan, then implement. Load when building something new, making cross-cutting changes, or when the solution space needs mapping before code is written.
disable-model-invocation: true
---

# Architect — Design Before Code

## When to Use This Skill

- Feature touches more than 2 files or subsystems
- The right solution isn't obvious yet
- You're introducing a new pattern, service, or integration
- Refactoring that changes structure, not just style
- Anything that will be hard to reverse

For small, scoped, obvious changes — skip this and implement directly.

---

## The Workflow: Explore → Plan → Implement

### Phase 1 — Explore (read only, no changes)
- Read relevant files to understand current structure
- Identify all affected touch points
- Surface constraints: performance, existing patterns, dependencies
- Ask clarifying questions if requirements are ambiguous
- Deliverable: a clear problem statement + list of affected areas

### Phase 2 — Plan (write the approach, not the code)
- Define the solution in plain language first
- Identify the interfaces/contracts before the implementation
- Call out trade-offs: what are the alternatives and why is this approach preferred?
- Flag risks: what could go wrong, what's irreversible
- Get alignment before writing code — a wrong plan is cheaper to fix than wrong code

### Phase 3 — Implement (execute the plan)
- Follow the plan; flag deviations as they arise
- Implement incrementally — verify each step before the next
- Run tests or verification at each meaningful milestone

---

## Design Patterns Reference

Use patterns when they solve a real problem, not to demonstrate knowledge.

**Creational**
- **Factory** — when object creation logic is complex or needs to vary
- **Builder** — when constructing objects with many optional parameters
- **Singleton** — use sparingly; prefer dependency injection

**Structural**
- **Adapter** — wrap incompatible interfaces without changing either side
- **Decorator** — add behavior without subclassing
- **Facade** — simplify a complex subsystem behind a clean interface
- **Proxy** — control access; add caching, logging, or auth transparently

**Behavioral**
- **Strategy** — swap algorithms or behaviors at runtime
- **Observer** — decouple producers from consumers of events
- **Command** — encapsulate operations for undo, queue, or audit
- **Repository** — abstract data access behind a domain-facing interface

**Architectural**
- **Layered (N-tier)** — separate presentation, business logic, and data access
- **Event-driven** — decouple services via events; good for async workflows
- **CQRS** — separate read and write models when they diverge significantly
- **Hexagonal (Ports & Adapters)** — keep domain logic independent of frameworks

---

## Interface Design First

Define what a module or service exposes before implementing it:
1. What are the inputs and outputs?
2. What are the error conditions?
3. What does the caller need to know vs. what's an implementation detail?
4. Does this interface make the happy path easy and the wrong path hard?

A well-designed interface survives implementation changes. Optimize for the caller's experience.

---

## Trade-off Framework

When choosing between approaches, evaluate on:
- **Correctness** — does it solve the actual problem?
- **Simplicity** — is it the simplest solution that works?
- **Reversibility** — how hard is it to change later?
- **Consistency** — does it fit existing patterns in the codebase?
- **Performance** — only relevant if there's a real constraint
