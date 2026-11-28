<p align="center">
  <img src="assets/banner.svg" alt="CritBet — Adversarial Critic -> Improver -> Verify plugin for Google Antigravity" width="100%">
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;&middot;&nbsp;
  <a href="#skills">Skills (19)</a> &nbsp;&middot;&nbsp;
  <a href="#agents">Agents (5)</a> &nbsp;&middot;&nbsp;
  <a href="#flags--behavior">Flags &amp; Behavior</a> &nbsp;&middot;&nbsp;
  <a href="LICENSE">MIT License</a>
</p>

---

**CritBet** is a modular plugin for **Google Antigravity** that turns code review, feature development, UI overhauls, greenfield project builds, and live visual QA into a disciplined multi-round adversarial loop.

A read-only critic (`hydrogen-critic`) or greenfield architect (`hydrogen-architect`) inspects your target and produces concrete findings or blueprints; a dedicated builder/improver (`hydrogen-improver` / `hydrogen-builder`) implements them; a fast visual QA agent (`hydrogen-screen`) sweeps live rendered UIs against an AAA studio / flagship enterprise craft bar; and mandatory verification + a 1-shot recovery gate ensures everything actually builds and passes.

## Install

### macOS / Linux

Install directly into `~/.gemini/config/plugins/critbet`:

```bash
curl -fsSL https://raw.githubusercontent.com/leonsuv/critbet/main/install.sh | bash
```

Or clone and inspect first:

```bash
git clone https://github.com/leonsuv/critbet.git
cd critbet
./install.sh --dry-run
./install.sh
```

To uninstall:

```bash
curl -fsSL https://raw.githubusercontent.com/leonsuv/critbet/main/install.sh | bash -s -- --uninstall
```

Or from a local clone:

```bash
./install.sh --uninstall
```

### Windows (PowerShell)

Install directly into `%USERPROFILE%\.gemini\config\plugins\critbet` (works in Windows PowerShell 5.1 and PowerShell 7+, with or without `git`):

```powershell
irm https://raw.githubusercontent.com/leonsuv/critbet/main/install.ps1 | iex
```

Or clone and inspect first (uses `-ExecutionPolicy Bypass` in case local `.ps1` execution is restricted):

```powershell
git clone https://github.com/leonsuv/critbet.git
cd critbet
powershell -ExecutionPolicy Bypass -File .\install.ps1 -DryRun
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

To uninstall:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/leonsuv/critbet/main/install.ps1))) -Uninstall
```

Or from a local clone:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
```

Start a new Antigravity conversation and type `/critbet` to see all 19 slash commands.

## Skills

### Full-Spectrum Audit

| Command | Focus | Usage |
| :--- | :--- | :--- |
| `/critbet` | All 9 applicable audit modules at once | `/critbet [N] [scope] [--force] [--screen]` |

### Greenfield Build (`LOOP_MODE = build`)

Round 1 runs `Architect & Scaffold` (`hydrogen-architect` -> `hydrogen-builder`) plus orchestrator-verified dependency bootstrap; Rounds `2..N` hand off to `hydrogen-critic` -> `hydrogen-improver` (`Harden & Polish`).

| Command | Focus | Usage |
| :--- | :--- | :--- |
| `/critbet-build` | Universal greenfield project (any stack/domain) | `/critbet-build [N] [spec] [--dir <path>] [--force] [--screen]` |
| `/critbet-build-web` | Web apps & sites (AAA UI, a11y, SEO, security) | `/critbet-build-web [N] [spec] [--dir <path>] [--force] [--screen]` |
| `/critbet-build-app` | Desktop, macOS, or mobile apps (native craft, lifecycle) | `/critbet-build-app [N] [spec] [--dir <path>] [--force] [--screen]` |
| `/critbet-build-api` | Backend APIs & microservices (contracts, auth, tests) | `/critbet-build-api [N] [spec] [--dir <path>] [--force]` |
| `/critbet-build-cli` | CLI tools & scripts (flags, exit codes, safe I/O, tests) | `/critbet-build-cli [N] [spec] [--dir <path>] [--force]` |

### Discover, Add & Overhaul (`LOOP_MODE = add` / `recreate`)

| Command | Focus | Usage |
| :--- | :--- | :--- |
| `/critbet-feat-add` | Discover & build high-leverage features in alternating add + harden waves | `/critbet-feat-add [N] [scope] [--force]` |
| `/critbet-ui-add` | Discover & add UI components, views, and interactive states, then harden | `/critbet-ui-add [N] [scope] [--force] [--screen]` |
| `/critbet-ui-recreate` | Full ground-up UI/UX overhaul on Round 1, ruthless polish on Rounds `2..N` | `/critbet-ui-recreate [N] [scope] [--force] [--screen]` |
| `/critbet-test` | Find high-risk untested paths, write deterministic tests, fix surfaced bugs | `/critbet-test [N] [scope] [--force]` |

### Audit Specialists (`LOOP_MODE = audit`)

Every specialist focuses deeply on its domain while still catching and fixing real cross-cutting `CRITICAL` / `HIGH` / `MEDIUM` defects.

| Command | Focus | Usage |
| :--- | :--- | :--- |
| `/critbet-bug` | Logic bugs, race conditions, edge cases, state corruption, leaks | `/critbet-bug [N] [scope] [--force]` |
| `/critbet-cyber` | Auth/authz, injection, XSS/SSRF, secrets hygiene, hardening | `/critbet-cyber [N] [scope] [--force]` |
| `/critbet-feat` | Existing feature completeness, UX flows, API/CLI ergonomics | `/critbet-feat [N] [scope] [--force]` |
| `/critbet-ui` | Layout, responsive breakpoints, accessibility, AAA/enterprise visual bar | `/critbet-ui [N] [scope] [--force] [--screen]` |
| `/critbet-perf` | Hot paths, complexity, N+1/blocking I/O, allocations, latency | `/critbet-perf [N] [scope] [--force]` |
| `/critbet-refactor` | Structural cleanup, deduplication, decoupling, dead-code removal | `/critbet-refactor [N] [scope] [--force]` |
| `/critbet-seo` | Metadata, semantic HTML, JSON-LD, crawlability, Core Web Vitals | `/critbet-seo [N] [scope] [--force]` |
| `/critbet-github` | README craft, CI/CD workflows, security/community docs, release hygiene | `/critbet-github [N] [scope] [--force]` |

### Self-Improvement

| Command | Focus | Usage |
| :--- | :--- | :--- |
| `/critbet-learn` | Extract reusable, privacy-scrubbed lessons from chat or project git history into the global CritBet plugin | `/critbet-learn [N] [from chat \| from project \| focus] [--force]` |

## Agents

| Agent | Permissions | Role |
| :--- | :--- | :--- |
| `hydrogen-critic` | Read-only (`read_file`) | Audits diffs/files, proposes bounded additions (`add`), authors UI redesign blueprints (`recreate`) |
| `hydrogen-improver` | Edit + guarded shell | Applies surgical fixes, implements additions, executes UI overhauls |
| `hydrogen-architect` | Read-only (`read_file`) | Designs greenfield Architecture Blueprints and ordered build plans (`build` Round 1) |
| `hydrogen-builder` | Edit + guarded shell | Scaffolds complete, zero-stub MVPs from blueprints (`build` Round 1) |
| `hydrogen-screen` | Read + screenshot/QA | Sweeps live web/desktop/native UIs, inspects every screenshot with `read_file`, and enforces an AAA studio / flagship enterprise craft bar |

## Flags & Behavior

- **Recommended Model (Gemini 4 Hydrogen):** Select **Gemini 4 Hydrogen** in Antigravity's model picker when running `/critbet*`. Antigravity's plugin loader does not support pinning a `model:` field inside `agents/*.md`, so all 5 `hydrogen-*` subagents inherit your active conversation model—running on Gemini 4 Hydrogen keeps multi-round loops fast and avoids burning Neon/Pro quota.
- **Clean Upgrades:** Both `install.sh` (macOS/Linux) and `install.ps1` (Windows PowerShell) replace the entire plugin directory atomically and automatically remove any legacy loose CritBet skills or old `neon-*` agent files under `~/.gemini/config/{agents,skills}`.
- **`[N]` (optional, default `3`, clamped `[1, 20]`):** Maximum number of rounds, not a forced minimum. Without `--force`, CritBet **stops immediately** as soon as `hydrogen-critic` returns `Verdict: CLEAN` and jumps straight to Verification.
- **`--force`:** Continues auditing distinct sub-dimensions after a `CLEAN` verdict, with an automatic spin-guard that stops after 2 consecutive `CLEAN` rounds.
- **`--screen`:** Forces a fast initial full-app visual sweep before Round 1 (or post-scaffold in `build` mode) and a mandatory final visual sweep before the Final Report, with up to 1 bounded visual-recovery pass if visual defects remain. Even without `--screen`, both `hydrogen-critic` and `hydrogen-improver` can trigger bounded on-demand visual checks whenever needed.
- **`--dir <path>` (`build` skills):** Target directory for greenfield scaffolding (validated to stay inside the active workspace root).
- **Recovery Gate:** If post-loop build/test/lint verification fails, CritBet automatically runs 1 final root-cause Critic -> Improver pass and re-verifies before reporting honestly.

## License

Released under the [MIT License](LICENSE).
