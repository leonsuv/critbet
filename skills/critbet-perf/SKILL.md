---
name: critbet-perf
description: "Audit & fix performance: hot paths, algorithmic complexity, N+1/blocking I/O, allocations, and latency (plus cross-cutting defects). Usage: /critbet-perf [N] [scope] [--force]"
---

# CritBet Performance Specialist (`SKILL_TAG = CritBet-Perf`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

## Primary Niche Focus (`perf`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **measurable runtime performance and efficiency** (avoiding premature micro-optimizations that hurt clarity without real payoff):
- Algorithmic and hot-path bottlenecks: quadratic/exponential loops over unbounded inputs, redundant allocations/copies, repeated regex/parser compilation, and uncached expensive computations.
- Data and I/O efficiency: N+1 queries, missing batching/pagination/streaming, synchronous or blocking I/O on hot paths, unindexed lookups, and chatty network round-trips.
- Frontend and runtime latency: unnecessary re-renders, missing memoization/virtualization on large lists, oversized bundles or heavy eager imports, unoptimized media/assets, and main-thread jank.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `perf` (such as correctness/concurrency bugs, security vulnerabilities, memory leaks, or broken features), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
