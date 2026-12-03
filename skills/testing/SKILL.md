---
name: testing
description: Testing strategy and design — test pyramid, what to test, how to structure tests, when not to test. Load when writing tests, evaluating test coverage, or deciding on a testing approach for a feature.
disable-model-invocation: true
---

# Testing

## The Test Pyramid

```
        /\
       /  \   E2E / Integration
      /----\  (few, slow, high confidence)
     /      \
    /--------\ Integration / API tests
   /          \ (moderate, catch contract breaks)
  /------------\
 /              \ Unit tests
/________________\ (many, fast, catch logic errors)
```

More unit tests than integration tests. More integration tests than E2E. Invert this pyramid and you have a slow, brittle suite.

---

## What to Test

**Test behavior, not implementation:**
- Test what the code does, not how it does it
- If refactoring internals breaks tests without changing behavior, the tests are testing the wrong thing

**High-value test targets:**
- Business logic and domain rules — the core of what the application does
- Edge cases: empty input, zero, null/undefined, max values, concurrent access
- Error paths: what happens when a dependency fails, input is invalid, a limit is exceeded
- Public interfaces/contracts: what callers depend on

**Lower-value targets (test sparingly or not at all):**
- Simple getters/setters with no logic
- Framework/library behavior — trust the library's tests
- Private implementation details
- Code that's purely a pass-through with no logic

---

## Test Design

**One assertion per concept** — a test that fails should tell you exactly what broke

**Arrange / Act / Assert:**
```
// Arrange — set up the state
// Act — call the thing being tested
// Assert — verify the outcome
```

**Naming — describe the scenario, not the method:**
- Bad: `testCalculate()`
- Good: `calculate_returnsZero_whenInputIsEmpty()`
- Or: `"returns zero when input is empty"`

**Test isolation:**
- Each test should be independent — no shared mutable state between tests
- Tests should not depend on execution order
- Use test fixtures or setup/teardown to reset state, not global variables

**Avoid testing your mocks:**
- If the test only passes because the mock is set up to return the right value, you're testing the mock, not the code
- Prefer real implementations over mocks at boundaries you control

---

## When to Mock

Mock when:
- The dependency is external (network, filesystem, database) and you want speed + isolation
- The dependency is expensive, slow, or non-deterministic
- You want to test error paths that are hard to trigger with real dependencies

Don't mock:
- Internal modules you own — use real implementations
- To avoid writing integration tests — integration tests catch real bugs mocks miss
- When the mock setup is more complex than using the real thing

---

## Integration vs Unit: The Right Split

Use **unit tests** for: algorithms, transformations, validation logic, business rules  
Use **integration tests** for: database queries, API endpoints, message consumers, file I/O  
Use **E2E tests** for: critical user journeys only — login, checkout, core workflow

If an integration test fails and you don't know which unit is broken — add a unit test that isolates it. Don't just fix the integration test.
