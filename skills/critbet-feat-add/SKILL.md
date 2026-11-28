---
name: critbet-feat-add
description: "Discover & add high-leverage new features grounded in the existing codebase, then harden and verify them. Usage: /critbet-feat-add [N] [scope] [--force]"
---

# CritBet Feature Builder (`SKILL_TAG = CritBet-Feat-Add`, `LOOP_MODE = add`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine (including `add`-mode target discovery and alternating `Discover+Add` / `Harden` waves).

## Primary Niche Focus (`feat`)
On **`Discover+Add`** rounds (`PHASE = add`), instruct `hydrogen-critic` to propose **1–2 cohesive, high-leverage net-new features** grounded in the project's architecture:
- High-impact product capabilities, missing user workflows, power-user ergonomics (e.g., filtering/search, export/import, keyboard shortcuts, CLI subcommands/flags, batch operations, undo/dry-run) that naturally extend what already exists.
- Concrete specification per proposal: exact target/new file paths, integration points in existing code, edge cases (empty/error/loading/cancellation states), and acceptance criteria.
- Strict anti-bloat discipline: return `CLEAN` if no genuinely valuable, cohesive feature additions remain—never pad with gimmicks.

On **`Harden`** rounds (`PHASE = audit`), instruct `hydrogen-critic` to ruthlessly audit all newly added and modified files for wiring bugs, edge cases, regressions, and security/reliability flaws.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `feat` (such as bugs, security flaws, UI/a11y regressions, or missing tests), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
