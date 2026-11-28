---
name: critbet-github
description: "Audit & fix GitHub repo craft: README, CI/CD workflows, security/community docs, and release hygiene (plus cross-cutting defects). Usage: /critbet-github [N] [scope] [--force]"
---

# CritBet GitHub Repo Specialist (`SKILL_TAG = CritBet-GitHub`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

## Primary Niche Focus (`github`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **GitHub repository quality and maintainer hygiene**:
- Documentation craft: crisp, authentic `README.md` (no generic filler or broken badges), accurate install/usage/uninstall commands, valid relative links and heading anchors, and clear visuals/architecture where helpful.
- Repo essentials and automation: `LICENSE`, `.gitignore`, `.github/workflows/` (CI build/test triggers, pinned action versions, least-privilege `permissions:`), issue/PR templates, and `SECURITY.md` / `CONTRIBUTING.md` where appropriate.
- Release and git hygiene: no leaked secrets or build artifacts, reproducible scripts, accurate package/manifest metadata, and clean cross-platform or OS-specific caveats.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `github` (such as script/code bugs, command injection/security flaws, or broken features), it **must still report them** tagged by category (e.g., `**[HIGH][cyber]**`, `**[HIGH][bug]**`), and `hydrogen-improver` must fix them too.
