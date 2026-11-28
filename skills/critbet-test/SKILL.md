---
name: critbet-test
description: "Discover & add unit, integration, and regression tests for high-risk uncovered code paths, then harden them. Usage: /critbet-test [N] [scope] [--force]"
---

# CritBet Test Suite Builder (`SKILL_TAG = CritBet-Test`, `LOOP_MODE = add`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine (including `add`-mode target discovery and alternating `Discover+Add` / `Harden` waves).

## Primary Niche Focus (`test`)
On **`Discover+Add`** rounds (`PHASE = add`), instruct `hydrogen-critic` to propose **1–2 cohesive, high-leverage test suites or test expansions** using the repository's existing test framework and conventions:
- Target the highest-risk uncovered paths first: core business logic, parsers/serializers, state transitions, auth/validation boundaries, and public API/CLI contracts.
- Cover real failure modes and edge cases: boundary values, empty/malformed inputs, error/retry paths, async/concurrency hazards, and regression scenarios.
- Concrete specification per proposal: exact test file paths, source files under test, concrete assertions, and isolation/determinism requirements (no flaky timers, no network calls, no shared mutable state).
- Strict anti-bloat discipline: return `CLEAN` if critical paths are already well-tested—never write trivial coverage-padding tests.

On **`Harden`** rounds (`PHASE = audit`), instruct `hydrogen-critic` to audit newly added/modified tests for flakiness, over-mocking, weak assertions, missed edge cases, and any real production bugs uncovered by the tests.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects in the production code under test (such as logic bugs, security flaws, or broken error handling), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix both the production defect and its regression test.
