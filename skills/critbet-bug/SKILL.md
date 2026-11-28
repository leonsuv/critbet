---
name: critbet-bug
description: "Audit & fix bugs, edge cases, race conditions, state corruption, and resource leaks (plus cross-cutting defects). Usage: /critbet-bug [N] [scope] [--force]"
---

# CritBet Bug & Reliability Specialist (`SKILL_TAG = CritBet-Bug`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

## Primary Niche Focus (`bug`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **correctness and reliability**:
- Logic defects, off-by-one/boundary failures, null/nil/undefined dereferences, broken invariants, and type/contract mismatches.
- Concurrency and async hazards: race conditions, deadlocks, unhandled rejections, stale closures, non-atomic writes, and re-entrancy bugs.
- Error handling and resource safety: silent error swallowing, leaked file descriptors/timers/listeners/memory, and infinite loops. (For deep hot-path optimization, use `/critbet-perf`.)

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `bug` (such as security vulnerabilities, missing feature flows, UI flaws, or repo issues), it **must still report them** tagged by category (e.g., `**[CRITICAL][cyber]**`, `**[MEDIUM][ui]**`), and `hydrogen-improver` must fix them too.
