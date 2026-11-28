---
name: critbet-build-app
description: "Build from scratch: desktop (Windows/macOS/Linux) or mobile app with flagship UI craft, lifecycle safety, persistence, and optional --screen QA. Usage: /critbet-build-app [N] [spec] [--dir <path>] [--force] [--screen]"
---

# CritBet Greenfield App Builder (`SKILL_TAG = CritBet-Build-App`, `LOOP_MODE = build`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and [modules.md](../critbet/references/modules.md) and follow every step of the shared orchestration engine (including `build`-mode argument parsing, safe `OUTPUT_DIR` resolution, toolchain probing, Round 1 `Architect & Scaffold`, Orchestrator-Owned Post-Scaffold Bootstrap, and Rounds 2+ `Harden & Polish`).

## Primary Focus (`ui` + `feat` + `bug` + `perf`)
- **Round 1 (`Architect & Scaffold`, `hydrogen-architect` -> `hydrogen-builder`)**:
  - **Platform-Idiomatic Stack**: Select the right native or cross-platform stack grounded in `PROJECT_SPEC` and detected local toolchains (e.g., C#/.NET WPF, WinUI 3, or Avalonia via `*.csproj` for Windows/cross-platform desktop, Swift/SwiftUI via `Package.swift` for macOS, or Tauri/Electron/React Native/Flutter when explicitly requested and installed).
  - **AAA Game Studio / Flagship Enterprise UI Craft**: Define crisp window/screen hierarchy, native-feeling navigation/menus/shortcuts, disciplined typography and spacing tokens, light/dark appearance support, window resize/safe-area responsiveness, and complete interactive states (hover, focus, active, disabled, loading, empty, error) with full keyboard and accessibility support.
  - **App Lifecycle, State & Persistence**: Design deterministic unidirectional state management, atomic/safe local persistence (never corrupting user data on crash), clean background task cancellation, proper main-thread UI updates, and graceful permission/offline/error handling.
  - **Security, Tests & Hygiene**: Keep secrets out of source/plists/manifests/bundles (use Windows Credential Manager/DPAPI, macOS/OS Keychain, or platform secure storage patterns where relevant), include unit/state tests for core logic, `.gitignore`, and a concise `README.md` with exact build/run/test instructions.
- **Rounds 2+ (`Harden & Polish`, `hydrogen-critic` -> `hydrogen-improver`, `PHASE = audit`)**:
  - Audit UI polish, window/layout clipping, concurrency/main-thread hazards, resource/timer leaks, persistence edge cases, keyboard/a11y regressions, and test reliability—fixing every `CRITICAL`, `HIGH`, and `MEDIUM` defect.

## Visual Screening (`--screen`)
When `--screen` is passed (or when `hydrogen-critic` / `hydrogen-improver` triggers an on-demand `Visual Check Request` during Rounds 2+), follow the `build`-mode Visual Screening Routing, Post-Scaffold Sweep, On-Demand Check, and Mandatory Final Sweep rules in [core-loop.md](../critbet/references/core-loop.md) using `hydrogen-screen` (omit `Model`; remember compiled/native/desktop apps must be rebuilt and restarted before post-edit screenshots).

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside the primary app lenses (such as security/sandbox flaws, injection risks, or dead code), it **must still report them** tagged by category (e.g., `**[HIGH][cyber]**`, `**[HIGH][refactor]**`), and `hydrogen-improver` must fix them too.
