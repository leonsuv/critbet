---
name: critbet-ui-recreate
description: "Full UI overhaul: holistic AAA/enterprise redesign preserving data/logic contracts, then harden with optional --screen visual QA. Usage: /critbet-ui-recreate [N] [scope] [--force] [--screen]"
---

# CritBet UI Overhaul Specialist (`SKILL_TAG = CritBet-UI-Recreate`, `LOOP_MODE = recreate`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine (including `recreate`-mode target discovery, Round 1 `Blueprint+Overhaul`, and Rounds 2+ `Harden`).

## Primary Niche Focus (`ui`)
Every redesign and polish pass must meet an **AAA Game Studio / Flagship Enterprise Visual Bar**—eliminating any amateur, cluttered, or generic template appearance in favor of flagship visual hierarchy, surface depth, typography/spacing discipline, cohesive iconography, and razor-sharp interactive polish:
- **Round 1 (`Blueprint+Overhaul`, `PHASE = recreate`)**:
  Instruct `hydrogen-critic` to perform a holistic teardown of the target UI surface and produce a complete **Redesign Blueprint** covering:
  - Cohesive visual direction, layout architecture, and information hierarchy.
  - Unified design tokens (color palette, dark/light contrast, typography scale, spacing rhythm, radii/elevation).
  - Clean component hierarchy, responsive breakpoints, interaction states (hover/focus-visible/active/disabled/loading/error) across all controls (pages/views, dropdowns, text edit boxes, menus, options, checkboxes/toggles, modals/drawers, buttons, canvases/renders), and full keyboard/ARIA accessibility.
  - **Preserved Contracts**: explicitly list all underlying data models, API/store hooks, event handlers, routes, and business logic invariants that `hydrogen-improver` MUST preserve intact while overhauling the UI.
- **Rounds 2+ (`Harden`, `PHASE = audit`)**:
  Instruct `hydrogen-critic` to ruthlessly audit the rebuilt UI for AAA/enterprise visual craft, layout shifts (CLS), overflow/clipping, responsive defects, contrast/a11y regressions, and any accidentally broken data/event contracts so the redesign converges cleanly.

## Visual Screening (`--screen`)
When `--screen` is passed (or when `hydrogen-critic` / `hydrogen-improver` triggers an on-demand `Visual Check Request`), follow the Visual Screening Routing, Initial Sweep, On-Demand Check, and Mandatory Final Sweep rules in [core-loop.md](../critbet/references/core-loop.md) using `hydrogen-screen` / `browser` (`Model: "flash"`).

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `ui` (such as broken state logic, XSS/security flaws, SEO regressions, or runtime errors introduced during the overhaul), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
