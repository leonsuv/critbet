---
name: critbet-build-web
description: "Build from scratch: flagship web app or site with responsive AAA/enterprise UI, a11y, SEO, security, and optional --screen QA. Usage: /critbet-build-web [N] [spec] [--dir <path>] [--force] [--screen]"
---

# CritBet Greenfield Web Builder (`SKILL_TAG = CritBet-Build-Web`, `LOOP_MODE = build`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and [modules.md](../critbet/references/modules.md) and follow every step of the shared orchestration engine (including `build`-mode argument parsing, safe `OUTPUT_DIR` resolution, toolchain probing, Round 1 `Architect & Scaffold`, Orchestrator-Owned Post-Scaffold Bootstrap, and Rounds 2+ `Harden & Polish`).

## Primary Focus (`ui` + `feat` + `seo` + `cyber`)
- **Round 1 (`Architect & Scaffold`, `hydrogen-architect` -> `hydrogen-builder`)**:
  - **AAA Game Studio / Flagship Enterprise UI System**: Define cohesive visual direction, intentional surface depth/elevation, disciplined typography scale and spacing rhythm, accessible dark/light theme contrast, crisp responsive breakpoints (mobile, tablet, desktop), and complete interactive states (hover, focus-visible, active, disabled, loading, empty, error) across every control (navigation, dropdowns, forms/inputs, menus, toggles, modals/drawers, buttons, tables/canvases).
  - **Architecture & Routing**: Choose a clean web stack backed by detected local toolchains (e.g., TypeScript + Vite/React/Next/Astro/SvelteKit or lean semantic HTML/CSS/JS when zero-build fits best), with typed state/data contracts, clean component hierarchy, and zero stubbed routes or dead triggers.
  - **Accessibility, SEO & Web Security**: Enforce semantic landmarks (`<header>`, `<nav>`, `<main>`, `<footer>`, single `<h1>`), keyboard navigation, ARIA labels, document metadata (`<title>`, `<meta name="description">`, Open Graph, favicon), XSS-safe rendering, safe external links (`rel="noopener noreferrer"`), and sensible CSP/security headers where server-rendered.
  - **Verification & Hygiene**: Include unit/component tests covering core flows, `.gitignore`, and a concise `README.md` with exact dev/build/test commands.
- **Rounds 2+ (`Harden & Polish`, `hydrogen-critic` -> `hydrogen-improver`, `PHASE = audit`)**:
  - Ruthlessly audit layout integrity, overflow/clipping, CLS, contrast/a11y, responsive breakpoints, routing/state bugs, security hygiene, SEO metadata, and test coverage—fixing every `CRITICAL`, `HIGH`, and `MEDIUM` defect.

## Visual Screening (`--screen`)
When `--screen` is passed (or when `hydrogen-critic` / `hydrogen-improver` triggers an on-demand `Visual Check Request` during Rounds 2+), follow the `build`-mode Visual Screening Routing, Post-Scaffold Sweep, On-Demand Check, and Mandatory Final Sweep rules in [core-loop.md](../critbet/references/core-loop.md) using `hydrogen-screen` / `browser` (omit `Model`).

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside the primary web lenses (such as performance bottlenecks, memory leaks, broken build scripts, or architectural debt), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[HIGH][perf]**`), and `hydrogen-improver` must fix them too.
