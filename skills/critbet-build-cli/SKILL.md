---
name: critbet-build-cli
description: "Build from scratch: CLI or developer tool with ergonomic flags, deterministic exit codes, safe I/O, and end-to-end tests. Usage: /critbet-build-cli [N] [spec] [--dir <path>] [--force]"
---

# CritBet Greenfield CLI Builder (`SKILL_TAG = CritBet-Build-Cli`, `LOOP_MODE = build`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and [modules.md](../critbet/references/modules.md) and follow every step of the shared orchestration engine (including `build`-mode argument parsing, safe `OUTPUT_DIR` resolution, toolchain probing, Round 1 `Architect & Scaffold`, Orchestrator-Owned Post-Scaffold Bootstrap, and Rounds 2+ `Harden & Polish`).

## Primary Focus (`feat` + `bug` + `cyber` + `test`)
- **Round 1 (`Architect & Scaffold`, `hydrogen-architect` -> `hydrogen-builder`)**:
  - **Stack & Packaging**: Choose an idiomatic CLI stack grounded in `PROJECT_SPEC` and detected local toolchains (e.g., Go, Rust, C#/.NET, Python, TypeScript/Node, Swift) with a clean binary/entrypoint manifest and separation between CLI argument parsing and pure testable core logic.
  - **CLI Ergonomics & Cross-Platform Craft**: Provide clear `--help` / `--version`, intuitive subcommands/flags with sensible defaults, machine-readable output (`--json`) alongside clean human-readable output (respecting `NO_COLOR` / non-TTY pipes), `--dry-run` for destructive/mutating actions, UTF-8 and CRLF/LF-safe stdin/stdout/stderr discipline (data to `stdout`, diagnostics/errors to `stderr`), and deterministic non-zero exit codes.
  - **Safety & Reliability**: Guard against path traversal and Windows path edge cases (drive/UNC paths, reserved device names like `CON`/`NUL`), shell/command injection (never shell out with unescaped user input), unsafe temp files, partial/non-atomic file writes (using cross-platform atomic replace semantics), and unhandled signals (`SIGINT`/`Ctrl+C` and `SIGTERM` graceful shutdown).
  - **Tests & Docs**: Include automated unit + CLI end-to-end tests covering valid invocations, invalid flags, empty/malformed inputs, and exit codes, plus `.gitignore` and a concise `README.md` with install and usage examples.
- **Rounds 2+ (`Harden & Polish`, `hydrogen-critic` -> `hydrogen-improver`, `PHASE = audit`)**:
  - Audit flag parsing edge cases, path/encoding/newline handling, error messages, exit codes, security/filesystem safety, performance on large inputs, and test coverage—fixing every `CRITICAL`, `HIGH`, and `MEDIUM` defect.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside the primary CLI lenses (such as hot-path performance bottlenecks, messy coupling, or inaccurate README examples), it **must still report them** tagged by category (e.g., `**[HIGH][perf]**`, `**[HIGH][github]**`), and `hydrogen-improver` must fix them too.
