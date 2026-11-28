---
name: critbet-ui
description: "Audit & fix existing UI polish, layout, responsive breakpoints, accessibility, and UX friction with optional --screen visual QA. Usage: /critbet-ui [N] [scope] [--force] [--screen]"
---

# CritBet UI/UX Specialist (`SKILL_TAG = CritBet-UI`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

> **Scope Note**: This skill audits and polishes **existing** UI surfaces. To add new UI components/features use `/critbet-ui-add`; for a holistic UI redesign/overhaul use `/critbet-ui-recreate`.

## Primary Niche Focus (`ui`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **interface quality, UX, and accessibility** against an **AAA Game Studio / Flagship Enterprise Visual Bar**:
- **AAA / Enterprise Visual Bar**: Every screen and control must meet flagship craft—crisp visual hierarchy, disciplined typography scale and spacing rhythm, intentional surface depth/elevation, legible dark/light theme contrast, cohesive iconography, and zero amateur/template clutter.
- **Interactive controls & flows**: Audit every accessible page/view, dropdown/select, text edit box, menu, option, checkbox/toggle, modal/drawer, button, canvas/render, and core flow for overflow/clipping, responsive breakpoints, hover/focus-visible/active/disabled/loading/error states, keyboard navigation, focus management, and ARIA semantics.
- **UX friction**: Eliminate confusing or inconsistent microcopy, layout shifts (CLS), janky transitions, and inconsistent component styling.

## Visual Screening (`--screen`)
When `--screen` is passed (or when `hydrogen-critic` / `hydrogen-improver` triggers an on-demand `Visual Check Request`), follow the Visual Screening Routing, Initial Sweep, On-Demand Check, and Mandatory Final Sweep rules in [core-loop.md](../critbet/references/core-loop.md) using `hydrogen-screen` / `browser` (`Model: "flash"`).

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `ui` (such as functional bugs, XSS/security issues, SEO metadata gaps, or missing feature wiring), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][cyber]**`), and `hydrogen-improver` must fix them too.
