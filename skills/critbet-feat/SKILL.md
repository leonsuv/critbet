---
name: critbet-feat
description: "Audit & fix existing feature completeness, end-to-end UX flows, edge cases, and API/CLI ergonomics (plus cross-cutting defects). Usage: /critbet-feat [N] [scope] [--force]"
---

# CritBet Feature Specialist (`SKILL_TAG = CritBet-Feat`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

> **Scope Note**: This skill audits and polishes **existing** feature implementations. To discover and build net-new features, use `/critbet-feat-add`.

## Primary Niche Focus (`feat`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **feature completeness and product ergonomics**:
- Incomplete requirements, half-wired UI/API flows, dead buttons/flags, stubbed handlers, or broken end-to-end paths.
- User-facing ergonomics: sensible defaults, clear actionable error messages, idempotency, dry-run/reversibility where appropriate, and clean public API/CLI contracts.
- Missing input validation and real-world edge-case flows (empty states, cancellation, retries, offline/partial failure behavior).

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `feat` (such as bugs, security flaws, UI regressions, SEO gaps, or repo issues), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
