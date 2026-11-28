---
name: critbet-ui-add
description: "Discover & add new UI components, views, or interactive controls matching your design system, with optional --screen visual QA. Usage: /critbet-ui-add [N] [scope] [--force] [--screen]"
---

# CritBet UI Builder (`SKILL_TAG = CritBet-UI-Add`, `LOOP_MODE = add`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine (including `add`-mode target discovery and alternating `Discover+Add` / `Harden` waves).

## Primary Niche Focus (`ui`)
Hold every proposed and hardened UI addition to an **AAA Game Studio / Flagship Enterprise Visual Bar** (crisp visual hierarchy, disciplined typography/spacing rhythm, cohesive iconography, intentional surface depth, legible contrast, and zero amateur/cluttered UI):
- On **`Discover+Add`** rounds (`PHASE = add`), instruct `hydrogen-critic` to propose **1–2 cohesive, high-leverage UI additions** that fit naturally into the existing design system and component architecture:
  - Missing interactive controls, views, drawers/modals, empty/onboarding states, responsive navigation aids, command palettes, status indicators, or micro-interactions that materially elevate UX.
  - Concrete specification per proposal: exact target/new component & stylesheet paths, design-token alignment, responsive behavior, keyboard/ARIA accessibility, and acceptance criteria.
  - Strict anti-bloat discipline: return `CLEAN` if no genuinely valuable UI additions remain—do not clutter clean interfaces.
- On **`Harden`** rounds (`PHASE = audit`), instruct `hydrogen-critic` to ruthlessly audit newly added and modified UI (pages/views, dropdowns, text edit boxes, menus, options, checkboxes/toggles, modals/drawers, buttons, canvases/renders) for layout/overflow bugs, contrast, keyboard navigation, ARIA semantics, responsive breakpoints, AAA/enterprise visual craft, and functional wiring.

## Visual Screening (`--screen`)
When `--screen` is passed (or when `hydrogen-critic` / `hydrogen-improver` triggers an on-demand `Visual Check Request`), follow the Visual Screening Routing, Initial Sweep, On-Demand Check, and Mandatory Final Sweep rules in [core-loop.md](../critbet/references/core-loop.md) using `hydrogen-screen` / `browser` (`Model: "flash"`).

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `ui` (such as state bugs, XSS/security issues, SEO metadata gaps, or broken feature handlers), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
