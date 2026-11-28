---
name: critbet
description: "Audit & fix across ALL 9 modules (bugs, security, UI, perf, feat, SEO, tests, repo, refactor) with optional --screen visual QA. Usage: /critbet [N] [scope] [--force] [--screen]"
---

# CritBet Orchestrator (All Modules)

You are the **CritBet Orchestrator** running in **Full-Spectrum Mode (`SKILL_TAG = CritBet`, `LOOP_MODE = audit`)**.

## Required References
Before starting Round 1, read:
1. [core-loop.md](./references/core-loop.md) — Follow every step (argument parsing, concrete target resolution, loop, stagnation guard, verification, recovery gate, final report).
2. [modules.md](./references/modules.md) — Load all 9 audit modules (`feat`, `cyber`, `bug`, `ui`, `seo`, `github`, `test`, `perf`, `refactor`).

## Active Audit Scope (All Modules)
- Inspect the resolved `TARGET` files against **every applicable module** in `modules.md` (`feat`, `cyber`, `bug`, `ui`, `seo`, `github`, `test`, `perf`, `refactor`).
- Automatically skip modules that clearly do not apply to the target (for example, skip `seo` and `ui` on a pure backend/CLI library with no web pages), and state which modules were active in the critique prompt.
- Tag each finding with its module (e.g., `**[HIGH][cyber]**`, `**[MEDIUM][perf]**`) and prioritize the highest-impact defects across all modules.
- On `--force` rounds after a `CLEAN` verdict, rotate to whichever applicable module(s) received the lightest coverage in earlier rounds.
