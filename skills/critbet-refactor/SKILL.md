---
name: critbet-refactor
description: "Audit & fix structural debt: reduce coupling/duplication, remove dead code, and clarify contracts safely (plus cross-cutting defects). Usage: /critbet-refactor [N] [scope] [--force]"
---

# CritBet Refactoring Specialist (`SKILL_TAG = CritBet-Refactor`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

## Primary Niche Focus (`refactor`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **high-leverage, behavior-preserving structural improvements** (skipping cosmetic churn or speculative abstractions):
- Structural debt and complexity: god functions/modules, deep nesting, tangled cross-module coupling, duplicated non-trivial logic across siblings, and leaky abstractions.
- Dead code and hygiene: unreachable branches, unused exports/helpers/dependencies, redundant wrappers, and overly complex control flow that obscures intent.
- Contract clarity: tighten types/invariants, extract cohesive helpers/modules where reuse or clarity genuinely improves, and strictly preserve external APIs and observable behavior.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `refactor` (such as latent logic bugs, security flaws, race conditions, or broken edge cases), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
