---
name: critbet-build
description: "Build from scratch: complete greenfield project (any stack/domain), scaffolded and hardened end-to-end with optional --screen QA. Usage: /critbet-build [N] [spec] [--dir <path>] [--force] [--screen]"
---

# CritBet Greenfield Builder (`SKILL_TAG = CritBet-Build`, `LOOP_MODE = build`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and [modules.md](../critbet/references/modules.md) and follow every step of the shared orchestration engine (including `build`-mode argument parsing, safe `OUTPUT_DIR` resolution, toolchain probing, Round 1 `Architect & Scaffold`, Orchestrator-Owned Post-Scaffold Bootstrap, and Rounds 2+ `Harden & Polish`).

## Primary Focus (Full-Spectrum Greenfield Build)
- **Round 1 (`Architect & Scaffold`, `hydrogen-architect` -> `hydrogen-builder`)**:
  - Select the best pragmatic stack grounded in `PROJECT_SPEC` and detected local toolchains.
  - Design a clean, modular directory layout, explicit data/API/CLI/state contracts, security & error baseline, AAA Game Studio / Flagship Enterprise UI tokens (if UI-bearing), and exact standard bootstrap/verification commands.
  - Scaffold the complete project inside `OUTPUT_DIR` with zero-stub discipline—manifests, source modules, automated tests, `.gitignore`, and concise `README.md` with accurate install/run/test commands.
- **Rounds 2+ (`Harden & Polish`, `hydrogen-critic` -> `hydrogen-improver`, `PHASE = audit`)**:
  - Audit all newly created files in `OUTPUT_DIR` against Round 1's Architecture Blueprint contracts, Post-Scaffold Bootstrap/smoke output, and applicable quality lenses from [modules.md](../critbet/references/modules.md) (`feat`, `cyber`, `bug`, `ui`, `seo`, `github`, `test`, `perf`, `refactor`; automatically skip non-applicable modules such as `ui`/`seo` on headless tools).
  - Fix every `CRITICAL`, `HIGH`, and `MEDIUM` defect until the project builds, passes tests, and converges cleanly.

## Visual Screening (`--screen`)
When `--screen` is passed on a UI-bearing project (or when `hydrogen-critic` / `hydrogen-improver` triggers an on-demand `Visual Check Request` during Rounds 2+), follow the `build`-mode Visual Screening Routing, Post-Scaffold Sweep, On-Demand Check, and Mandatory Final Sweep rules in [core-loop.md](../critbet/references/core-loop.md) using `hydrogen-screen` / `browser` (omit `Model`).

## Cross-Cutting Rule
Treat every applicable lens in [modules.md](../critbet/references/modules.md) as a first-class requirement in Round 1 and a defect-hardening lens in Rounds 2+: never ignore a genuine `CRITICAL`, `HIGH`, or `MEDIUM` bug, security flaw, missing edge-case test, or broken contract—tag findings clearly (e.g., `**[HIGH][cyber]**`, `**[HIGH][bug]**`) and fix them all.
