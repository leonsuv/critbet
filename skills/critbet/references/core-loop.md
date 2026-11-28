# CritBet Shared Orchestration Engine

All `/critbet*` skills execute this exact loop using the 5-agent **Hydrogen** CritBet roster (designed to run with **Gemini 4 Hydrogen** selected in Antigravity's model picker so the orchestrator and every subagent inherit Gemini 4 Hydrogen without burning Pro/Neon quota): `hydrogen-architect` and `hydrogen-builder` (`invoke_subagent` with `Model: "inherit"`, used in `LOOP_MODE = build` Round 1 `Architect & Scaffold`), `hydrogen-critic` and `hydrogen-improver` (`invoke_subagent` with `Model: "inherit"`, used in `audit`/`add`/`recreate` and `build` Rounds 2+ `Harden & Polish`), plus optional visual QA screening via `hydrogen-screen` (`TypeName: "hydrogen-screen"`, **omit `Model`** so it inherits the active Gemini 4 session model—never pass `Model: "flash"` or an invalid raw model string to `invoke_subagent.Model`, and never add a `model:` frontmatter key to `agents/*.md` since Antigravity's plugin loader drops agents that declare `model:`) and the built-in `browser` subagent (`TypeName: "browser"`, **omit `Model`** so it does not route to deprecated Flash; prefer `hydrogen-screen` for visual inspection).

Each skill declares:
- `SKILL_TAG`: Display tag for progress lines and reports (e.g., `CritBet-Cyber`, `CritBet-Feat-Add`, `CritBet-Build`).
- `LOOP_MODE`: One of `audit` (default), `add`, `recreate`, or `build`.

## 1. Parse Arguments & Resolve Target
From the user's `/critbet*` invocation (e.g., `/critbet-ui 3 src/ --screen --force` or `/critbet-build 3 "task tracker CLI in Go" --dir ./task-cli`):
- Strip known flags **before** positional `MAX_LOOPS` / `TARGET` / `PROJECT_SPEC` parsing:
  - `FORCE_ALL`: `true` if `--force` is present, otherwise `false` (strip `--force`).
  - `SCREEN_MODE`: `true` if `--screen` is present, otherwise `false` (strip `--screen`).
  - `OUTPUT_DIR` (`LOOP_MODE = build` only): Parse strictly from `--dir <path>` or `--dir=<path>`, stripping `--dir` and its value before positional parsing. If `--dir` is present with a missing/empty value (or followed directly by another flag), ask the user for a valid path or fail cleanly instead of consuming `MAX_LOOPS` or `PROJECT_SPEC`.
- `MAX_LOOPS`: Parse only if the first remaining positional token is a standalone integer (`^-?\d+$`), clamped to `[1, 20]`. Otherwise default to `3` and keep all remaining positional tokens in `TARGET` (or `PROJECT_SPEC` for `build`).
- `TARGET`: Remaining non-flag positional tokens specifying files, folders, globs, or focus area (or `PROJECT_SPEC` when `LOOP_MODE = build`). A skill may explicitly override `TARGET` resolution (for example, `/critbet-learn` parses positional tokens as learning source/focus and always targets the global plugin directory: `~/.gemini/config/plugins/critbet/` on macOS/Linux or `%USERPROFILE%\.gemini\config\plugins\critbet\` / `$env:USERPROFILE\.gemini\config\plugins\critbet` on Windows). Otherwise, resolve deterministically based on `LOOP_MODE`:
  - **For `LOOP_MODE = audit`**:
    1. Uncommitted files (`git diff --name-only --diff-filter=d`, `git diff --cached --name-only --diff-filter=d`, and untracked files via `git ls-files --others --exclude-standard`; keep deleted files in diff hunks only, never in the `read_file` path list).
    2. If the working tree is clean, fall back to the latest commit using a root-safe command (`git diff-tree --no-commit-id --name-only -r --root --diff-filter=d HEAD`).
    3. If still empty or not a git repository, ask the user for a `TARGET` and stop rather than running empty rounds.
  - **For `LOOP_MODE = add` or `recreate`**:
    1. If there are relevant uncommitted in-scope changes, include them alongside the project context; otherwise (when there are no relevant uncommitted changes), **do not** restrict to `HEAD`'s commit diff—discover the project's primary source, UI, or test files (and key entrypoints/manifests) matching the skill's domain.
    2. Respect `.gitignore`, exclude `.git/`, vendored/build directories (e.g., `node_modules/`, `dist/`, `build/`, `.next/`, `target/`), and binary files, and cap/prioritize the file list sensibly so subagent context stays focused.
    3. If no source/UI files can be discovered, ask the user for a `TARGET` and stop.
  - **For `LOOP_MODE = build`**:
    1. Set `PROJECT_SPEC` from the remaining positional tokens (after stripping `--force`, `--screen`, `--dir <path>` / `--dir=<path>`, and optional `MAX_LOOPS`). Explicit `OUTPUT_DIR` is accepted **only** via `--dir <path>` / `--dir=<path>` (never guessed from positional tokens).
    2. If `PROJECT_SPEC` is empty, check for a local `SPEC.md` or `PRD.md` in the workspace and use it as `PROJECT_SPEC`; if neither exists, ask the user what to build and stop rather than running empty rounds.
    3. Resolve and validate `OUTPUT_DIR` safely before Round 1:
       - If not explicitly specified via `--dir`, use `.` when the workspace is empty or contains only `.git`, dotfiles, `README.md`, `LICENSE`, `SPEC.md`, or `PRD.md`; otherwise derive a clean kebab-case subdirectory name from `PROJECT_SPEC` (e.g., `./invoice-cli`).
       - Canonicalize `OUTPUT_DIR` (resolving `..` and any symlinks along existing parent segments) and **reject** any path or symlink resolving outside the active workspace root unless explicitly confirmed by the user.
       - Verify that the resolved `OUTPUT_DIR` (whether explicit or auto-derived) is not an existing non-empty directory containing unrelated files (anything beyond `.git`, dotfiles, `README.md`, `LICENSE`, `SPEC.md`, `PRD.md`); if it is, ask the user to confirm or disambiguate the target directory instead of overwriting existing files.
    4. Inspect any existing workspace files (such as `SPEC.md`/`PRD.md` or starter manifests) and probe available local toolchains using OS-appropriate lookup (`Get-Command`/`where.exe` on Windows, `command -v` on macOS/Linux) for installed runtimes (`node`, `npm`/`pnpm`/`bun`, `python`/`py`/`python3`, `uv`/`pip`, `dotnet`, `pwsh`, `swift`, `cargo`, `go`, etc.) so Round 1 `hydrogen-architect` architects for installed local runtimes and real workspace context.
- **Resolve concrete paths**: Before entering the loop (and for existing context files in `build` Round 1), expand any directory or glob in `TARGET` into concrete file paths (and capture relevant `git diff` hunks when auditing uncommitted changes) so read-only `hydrogen-critic` / `hydrogen-architect` can inspect them directly with `read_file`. Respect `.gitignore`; exclude `.git/`, vendored/build directories, and binary files; and prioritize/cap the list if a target directory is very large.

### Visual Screening Routing (`--screen` & On-Demand Checks)
Whenever running an initial/final sweep (`SCREEN_MODE = true`) or an on-demand `Visual Check Request` (in any run):
- **Web apps**: Use one deterministic path—either (a) invoke the built-in `browser` subagent (`TypeName: "browser"`, **omit `Model`** so it does not route to deprecated Flash) to exercise interactive states and save screenshots to concrete file paths inside the run's scratch directory, then pass those exact paths to `hydrogen-screen` (`TypeName: "hydrogen-screen"`, **omit `Model`**—never pass `Model: "flash"` or an invalid raw model string) for mandatory `read_file` visual inspection and AAA Game Studio / Flagship Enterprise rubric scoring; or (b) invoke `hydrogen-screen` (**omit `Model`**) directly to run a batched headless sweep, capture screenshots into the scratch directory, and inspect every image via `read_file`.
- **Native Desktop / Electron apps (Windows, macOS, Linux)**: Invoke `hydrogen-screen` (`TypeName: "hydrogen-screen"`, **omit `Model`**—never pass `Model: "flash"`) directly to launch or attach to the app, sweep windows and interactive controls, capture screenshots, and inspect every image via `read_file`.
- **Non-UI targets**: If `SCREEN_MODE = true` on a headless/backend/library repository with no runnable UI surface, record `SKIPPED (no runnable UI surface detected)` and proceed with the normal loop instead of stalling.
- **Scratch directory & server/app lifecycle**: Create a single private per-run screenshot scratch directory—on macOS/Linux via `mktemp -d "${TMPDIR:-/tmp}/critbet-screen-XXXXXX"` with `chmod 700`, and on Windows PowerShell via `Join-Path $env:TEMP ("critbet-screen-" + [guid]::NewGuid().ToString("N").Substring(0,8))` created with `New-Item -ItemType Directory -Force`—and pass its path to `browser` / `hydrogen-screen`. Hot-reloading (HMR) dev servers may be reused across sweeps within a run (passing their URL/PID context); however, compiled, native, desktop, or non-HMR apps **must be rebuilt and restarted** after source edits before taking any post-edit screenshots (including Step 2.3 on-demand checks and Step 5 sweeps). All orchestrator-started processes and the scratch directory are cleaned up unconditionally before Step 6.

### Mandatory Initial Visual Sweep (when `SCREEN_MODE = true`)
- **For `LOOP_MODE = audit`, `add`, or `recreate`**: Before Round 1, run a fast `full-sweep` (`initial`) across all accessible screens, controls, and core flows using the routing rules above:
  - Emit: `[{SKILL_TAG} Screen:Initial] Swept {N} screens/flows -> {Visual Verdict} ({K} visual findings).`
  - Pass the full Visual Report (including screenshot paths and AAA/Enterprise bar assessment) into Round 1 `hydrogen-critic`.
- **For `LOOP_MODE = build`**: Skip the pre-Round-1 sweep when no runnable UI exists yet **without** marking visual screening `SKIPPED`. Instead, run the first `full-sweep` (`post-scaffold`) immediately after Round 1 + Post-Scaffold Bootstrap (when `MAX_LOOPS >= 2` and a runnable UI surface was built), emit `[{SKILL_TAG} Screen:Post-Scaffold] Swept {N} screens/flows -> {Visual Verdict} ({K} visual findings).`, and pass that Visual Report into Round 2 `hydrogen-critic`. Always run Step 5 Mandatory Final Visual Sweep unless the built project genuinely has no runnable UI surface (in which case record `SKIPPED (no runnable UI surface detected)`).

## 2. Main CritBet Loop (`round = 1` to `MAX_LOOPS`)
Track `round`, `consecutive_clean = 0`, cumulative `Skipped` items from `hydrogen-improver`, and (for `add`/`recreate`/`build`) files created or overhauled.

### Determine Round Phase (`PHASE` & `PHASE_LABEL`)
Before each round, compute the active subagent phase from `LOOP_MODE`, `round`, and `MAX_LOOPS`:
- **`LOOP_MODE = audit`**:
  - Every round: `PHASE = audit` (no phase tag needed in progress line).
- **`LOOP_MODE = add`**:
  - If `MAX_LOOPS == 1`: Round 1 runs `PHASE = add` (`PHASE_LABEL = Discover+Add`).
  - If `MAX_LOOPS >= 2`:
    - Odd rounds **except** the final round (`round % 2 == 1 && round < MAX_LOOPS`): `PHASE = add` (`PHASE_LABEL = Discover+Add`, capped at 1–2 cohesive additions per wave).
    - Even rounds **and** the final round (`round % 2 == 0 || round == MAX_LOOPS`): `PHASE = audit` (`PHASE_LABEL = Harden`, auditing newly created and modified files for correctness, wiring, edge cases, and regressions).
- **`LOOP_MODE = recreate`**:
  - Round 1: `PHASE = recreate` (`PHASE_LABEL = Blueprint+Overhaul`).
  - Rounds `2..MAX_LOOPS`: `PHASE = audit` (`PHASE_LABEL = Harden`, hardening and polishing the rebuilt UI with `ui` + cross-cutting focus so the overhaul converges instead of thrashing).
- **`LOOP_MODE = build`**:
  - Round 1: `PHASE = build` (`PHASE_LABEL = Architect & Scaffold`) — dispatches `hydrogen-architect` -> `hydrogen-builder` (visual check requests are disallowed before Post-Scaffold Bootstrap), followed immediately by **Orchestrator-Owned Post-Scaffold Bootstrap** (and the `post-scaffold` visual sweep if `SCREEN_MODE = true`, `MAX_LOOPS >= 2`, and a runnable UI surface was built).
  - Rounds `2..MAX_LOOPS`: `PHASE = audit` (`PHASE_LABEL = Harden & Polish`) — hands off to `hydrogen-critic` -> `hydrogen-improver` (`PHASE = audit`), populating `TARGET` with all newly created files in `OUTPUT_DIR` (excluding `.git/`, `node_modules/`, `dist/`, `build/`, `target/`, `.build/`, `.next/`, and binary files) and passing Round 1's Architecture Blueprint contracts + Post-Scaffold Bootstrap/smoke output + post-scaffold Visual Report (if available).
  - If `MAX_LOOPS == 1`: executes Round 1 (`Architect & Scaffold`) -> Post-Scaffold Bootstrap -> Step 3 (Verification) -> Step 4 (Recovery Gate) -> Step 5 (Final Visual Sweep & Cleanup) -> Step 6.

### Round 1 Execution for `LOOP_MODE = build` (`Architect & Scaffold`)
When `LOOP_MODE = build` and `round == 1`, execute these exact steps instead of the Critic/Improver loop:
1. **Architect**: Delegate to `hydrogen-architect` (`invoke_subagent`, `TypeName: "hydrogen-architect"`, `Model: "inherit"`) with:
   - `PROJECT_SPEC`, resolved `OUTPUT_DIR`, any existing workspace context files (concrete paths), and the detected local toolchains.
   - The active **Focus Module name(s)**, domain blueprint/design checklist (from the invoking `critbet-build*` skill and `modules.md`), and the **Cross-Cutting Rule**.
   - `hydrogen-architect` returns the complete **Architecture Blueprint** (stack & rationale, directory layout, file-by-file plan, data/API/CLI/state contracts, security/error baseline, AAA/Enterprise UI design tokens if UI-bearing, exact bootstrap & verification commands) plus ordered build work items. (If `hydrogen-architect` returns an empty or unusable blueprint—e.g., missing stack, file plan, or build work items—stop immediately, skip `hydrogen-builder`, and report the failure in Step 6.)
2. **Scaffold**: Delegate to `hydrogen-builder` (`invoke_subagent`, `TypeName: "hydrogen-builder"`, `Model: "inherit"`) with:
   - `PROJECT_SPEC`, `OUTPUT_DIR`, and the exact Architecture Blueprint + ordered build work items returned by `hydrogen-architect`.
   - `hydrogen-builder` writes all dependency manifests, source files, tests, `.gitignore`, and concise `README.md` with zero-stub discipline, leaving package installation and full verification to the orchestrator. (If `hydrogen-builder` creates 0 files, stop and report the failure in Step 6.)
3. **Orchestrator-Owned Post-Scaffold Bootstrap**:
   - Inspect the Architecture Blueprint's bootstrap/install commands and the newly written manifests (`package.json`, `pyproject.toml`, `Cargo.toml`, `Package.swift`, `go.mod`, `*.csproj`, `*.sln`, etc.) inside `OUTPUT_DIR`.
   - **Safety Gate**: Verify that only standard, non-destructive package-manager commands scoped strictly to `OUTPUT_DIR` will run (e.g., `npm install`, `pnpm install`, `bun install`, `uv sync`, `pip install -e .`, `cargo fetch`, `swift package resolve`, `go mod tidy`, `dotnet restore`). Explicitly **reject** arbitrary download-and-execute or shell-escape vectors (`curl | sh`, `irm | iex`, `Invoke-WebRequest`/`Invoke-RestMethod` piped to `Invoke-Expression`/`iex`, `powershell -EncodedCommand`/`-enc`, `certutil`, `bitsadmin`, `cmd /c`), destructive commands, commands targeting paths outside `OUTPUT_DIR`, and any shell chaining, piping, or subshell constructs (`&`, `;`, `&&`, `||`, `|`, `` ` ``, `$()`). Execute each verified command individually inside `OUTPUT_DIR`.
   - Run the verified install command(s) plus a quick build/typecheck smoke check in `OUTPUT_DIR`.
   - If bootstrap or the smoke check fails and `MAX_LOOPS >= 2`, capture the exact failing command, exit code, and trimmed stdout/stderr to pass into Round 2 `hydrogen-critic`. (If `MAX_LOOPS == 1`, proceed directly to Step 3/Step 4 so the Verification & Recovery Gate handles it.)
4. **Populate `TARGET` & Optional Post-Scaffold Visual Sweep**:
   - Populate `TARGET` with all newly created files in `OUTPUT_DIR` (excluding `.git/`, `node_modules/`, `dist/`, `build/`, `target/`, `.build/`, `.next/`, and binary files).
   - If `SCREEN_MODE = true` and `MAX_LOOPS >= 2`: if a runnable UI surface was built and bootstrap succeeded enough to launch it, run the `post-scaffold` `full-sweep` via `hydrogen-screen` / `browser` (**omit `Model`**), emit `[{SKILL_TAG} Screen:Post-Scaffold] Swept {N} screens/flows -> {Visual Verdict} ({K} visual findings).`, and store the Visual Report for Round 2 `hydrogen-critic`. If a UI-bearing project was built but bootstrap/launch failed, record `DEFERRED (post-scaffold bootstrap failed)` (never `SKIPPED`) so Step 5 Final Visual Sweep still runs once fixed in later rounds. If the built project genuinely has no runnable UI surface, record `SKIPPED (no runnable UI surface detected)`.
5. **Progress Line**: Emit:
   `[{SKILL_TAG} 1/{MAX_LOOPS}][Architect & Scaffold] Architect designed {X}-file blueprint -> Builder scaffolded {Y} files.`

### Per-Round Execution (all `audit` / `add` / `recreate` rounds, and `build` Rounds `2..MAX_LOOPS`)
**Bounded Turn Guard (applies to both Step 2.1 `Critic` and Step 2.3 `Improver`)**: Cap on-demand visual checks to **max 1 per `hydrogen-critic` call and max 1 per `hydrogen-improver` call per round** (max 2/round total). Ignore any further `Visual Check Request` in the same step to prevent infinite loops.

For each round:
1. **Criticize**: Delegate to `hydrogen-critic` (`invoke_subagent`, `TypeName: "hydrogen-critic"`, `Model: "inherit"`) with:
   - `LOOP_MODE` and the round's active `PHASE` (`audit`, `add`, or `recreate`).
   - The active **Focus Module name(s)**, their concrete **criteria/checklist** (from the invoking skill or `modules.md`), any **skipped non-applicable modules**, and the **Cross-Cutting Rule**.
   - Concrete file paths resolved from `TARGET` (plus relevant `git diff` hunks when in `audit` phase on uncommitted changes; in `add`, `recreate`, and `build` `Harden` / `Harden & Polish` rounds, prioritize newly created and modified files).
   - The current round number (`round / MAX_LOOPS`), a 1-line summary of what changed in the previous round, all cumulative `Skipped` findings (with factual reasons) recorded across prior rounds, Round 1's **Preserved Contracts** from the Redesign Blueprint (during `recreate` `Harden` rounds) or Round 1's **Architecture Blueprint** contracts + Post-Scaffold Bootstrap/smoke output (during `build` `Harden & Polish` rounds), the latest Visual Report (if available), and the focus dimension if steering a forced round.
   - **On-Demand Visual Check (Critic)**: In **any** round (whether `SCREEN_MODE` is `true` or `false`), if `hydrogen-critic` returns `Verdict: NEEDS_VISUAL_CHECK` with a `### Visual Check Request` block, dispatch `hydrogen-screen` / `browser` (**omit `Model`**—never pass `Model: "flash"` or an invalid raw model string—so `hydrogen-screen` inherits the active Gemini 4 session model and `browser` avoids deprecated Flash; mode `on-demand`) with `hydrogen-critic`'s exact inspection instructions, then re-invoke `hydrogen-critic` once with the resulting Visual Report. On re-invocation, `hydrogen-critic` **must** return `NEEDS_WORK` or `CLEAN` (falling back to code-only critique if visual screening returned `BLOCKED` or `SKIPPED`).
2. **Early-Exit & Clean-Verdict Check**:
   - **Never** delegate to `hydrogen-improver` when `hydrogen-critic` returns `Verdict: CLEAN` or `Verdict: NEEDS_WORK` with 0 findings. Only treat an explicit `Verdict: CLEAN` (or `Verdict: NEEDS_WORK` with 0 findings) as clean—**never** an unhandled `Verdict: NEEDS_VISUAL_CHECK`.
   - If `Verdict: CLEAN` (or `Verdict: NEEDS_WORK` with 0 findings):
     - **Special rule for `LOOP_MODE = add` during an intermediate `Harden` round (`PHASE = audit`, `round + 1 < MAX_LOOPS`, and `consecutive_clean == 0`)**: Do **not** abort remaining `Discover+Add` waves just because an intermediate `Harden` pass after a productive `Discover+Add` wave returned `CLEAN`. Skip Step 2.3 for this round, emit `[{SKILL_TAG} {round}/{MAX_LOOPS}][Harden] Critic returned CLEAN -> skipped Improver.`, and continue to the next round.
     - **In all other cases** (`audit` rounds in `audit`/`recreate`/`build`, `Discover+Add` rounds in `add`, trailing `Harden` rounds with no remaining `Discover+Add` wave, or a `Harden` round immediately following a `CLEAN` `Discover+Add` wave):
       - If `FORCE_ALL` is `false`, **stop the loop early** and jump straight to Step 3.
       - If `FORCE_ALL` is `true`, increment `consecutive_clean`, skip Step 2.3 for this round, emit the CLEAN progress line, and steer the next round to a distinct sub-dimension of the active module(s). If `consecutive_clean >= 2`, **stop the loop early** to avoid pointless spin.
   - Otherwise, reset `consecutive_clean = 0`.
3. **Improve**: Delegate to `hydrogen-improver` (`invoke_subagent`, `TypeName: "hydrogen-improver"`, `Model: "inherit"`) with:
   - `LOOP_MODE` and the round's active `PHASE` (`audit`, `add`, or `recreate`).
   - The exact critique/proposal/blueprint report returned by `hydrogen-critic`.
   - The concrete `TARGET` file paths and active Focus Module context.
   - **Manifest Re-Install (`LOOP_MODE = build`)**: If `hydrogen-improver` modifies a dependency manifest (`package.json`, `pyproject.toml`, `Cargo.toml`, `Package.swift`, `go.mod`, `*.csproj`, `*.sln`, etc.) during a `Harden & Polish` round, the orchestrator re-runs the verified standard package-manager install command once individually inside `OUTPUT_DIR` (enforcing the Round 1 Safety Gate—no shell chaining/subshells) before any visual check or next round. If manifest re-install fails, capture the exact failing command, exit code, and trimmed stdout/stderr for the next round's `hydrogen-critic` and skip any on-demand visual check for that pass.
   - **On-Demand Visual Check (Improver)**: In **any** round (whether `SCREEN_MODE` is `true` or `false`), if `hydrogen-improver` includes a `### Visual Check Request` block (when unsure about a rendered UI change), rebuild/restart compiled, native, desktop, or non-HMR apps if files changed, then dispatch `hydrogen-screen` / `browser` (**omit `Model`**—never pass `Model: "flash"` or an invalid raw model string—so `hydrogen-screen` inherits the active Gemini 4 session model and `browser` avoids deprecated Flash; mode `on-demand`) with those exact instructions. If the Visual Report returns `ISSUES_FOUND`, re-invoke `hydrogen-improver` once with the Visual Report to patch the visual defects before advancing.
   - **Stagnation Guard**: If `hydrogen-improver` modifies 0 total files across the entire Step 2.3 (initial pass + any visual-check re-invocation, e.g., all findings skipped), record the skipped/disputed items, **stop the loop early**, and surface them in Step 6.
   - **Refresh Target List**: After each `hydrogen-improver` pass, update the concrete `TARGET` file list before the next round (add newly created in-scope files, remove deleted files, and refresh `git diff` hunks when auditing uncommitted changes).
4. **Progress Line**: Emit one concise status line:
   - `audit`: `[{SKILL_TAG} {round}/{MAX_LOOPS}] Critic found {X} issues -> Improver patched {Y} files.`
   - `add` / `recreate`: `[{SKILL_TAG} {round}/{MAX_LOOPS}][{PHASE_LABEL}] Critic produced {X} items -> Improver touched {Y} files.` (using `found {X} issues -> Improver patched {Y} files` on `Harden` rounds).
   - `build` (Rounds `2..MAX_LOOPS`): `[{SKILL_TAG} {round}/{MAX_LOOPS}][Harden & Polish] Critic found {X} issues -> Improver patched {Y} files.`

## 3. Verification Phase (Mandatory)
Once the loop finishes, verify everything actually works:
1. Detect the project's build/test/lint commands (e.g., `npm test`, `npm run build`, `pytest`, `python -m pytest`, `cargo test`, `swift build`, `swift test`, `dotnet build`, `dotnet test`, `gradle test`, `go test ./...`, typecheckers, or a direct smoke test)—scoped strictly to `OUTPUT_DIR` when `LOOP_MODE = build`—and run them in the terminal (executing inside `OUTPUT_DIR` when `LOOP_MODE = build`).
2. In addition to any detected suite, run any skill-mandated domain verification checks (e.g., `/critbet-learn`'s CritBet Plugin Integrity Suite) plus lightweight syntax/schema validation (e.g., JSON/YAML/TOML/XML parse checks) on any modified or newly created config, workflow, or structured-data files (inside `OUTPUT_DIR` when `LOOP_MODE = build`) not already covered by the suite.
3. If neither an automated suite, skill-mandated checks, nor applicable syntax/schema checks apply, record `SKIPPED (no automated checks detected)` for Step 6 and skip Step 4 (proceed directly to Step 5).

## 4. Recovery Gate (+1 CritBet on Failure)
- **If ALL checks pass** (or Verification was `SKIPPED`): Go to Step 5.
- **If ANY check fails**:
  1. Emit: `[{SKILL_TAG} Recovery] Verification failed. Running 1 final Critic -> Improver pass.`
  2. Delegate to `hydrogen-critic` in `PHASE = audit` with the **exact failing command, exit code, and trimmed/truncated stdout/stderr** (preserve the failure summary and relevant error tail/context without flooding subagent context), plus the modified/created file paths. (`NEEDS_VISUAL_CHECK` is **disallowed** during Step 4—`hydrogen-critic` must return `NEEDS_WORK` or `CLEAN`.)
  3. If `hydrogen-critic` returns `Verdict: CLEAN` or 0 actionable fixes, skip `hydrogen-improver` and the re-run, and report the failure directly in Step 6 (after Step 5).
  4. Otherwise, delegate to `hydrogen-improver` in `PHASE = audit` with `hydrogen-critic`'s root-cause analysis and fix list. If `hydrogen-improver` modifies 0 files, skip the redundant re-run and report the failure and skipped reasons directly in Step 6 (after Step 5).
  5. If `LOOP_MODE = build` and `hydrogen-improver` modified a dependency manifest (`package.json`, `pyproject.toml`, `Cargo.toml`, `Package.swift`, `go.mod`, `*.csproj`, `*.sln`, etc.), apply the Step 2.3 verified manifest re-install rule inside `OUTPUT_DIR` first; if re-install fails, skip the redundant verification re-run and report the install failure honestly in Step 6 (after Step 5). Otherwise, re-run the exact same verification commands once more (scoped to `OUTPUT_DIR` when `LOOP_MODE = build`).
  6. Do NOT loop again after this recovery pass—report the final pass/fail state honestly in Step 6.

## 5. Mandatory Final Visual Sweep & Unconditional Cleanup
1. **Final Visual Sweep (when `SCREEN_MODE = true`)**: After Step 3/4 completes—even if the main loop exited early on `CLEAN`—run a final `full-sweep` (`final`) across the app (unless visual screening was already `SKIPPED` for a non-UI target). For compiled, native, desktop, or non-HMR apps, rebuild and restart the app before capturing post-edit screenshots.
   - Emit: `[{SKILL_TAG} Screen:Final] Swept {N} screens/flows -> {Visual Verdict} ({K} visual findings).`
   - If `Visual Verdict == ISSUES_FOUND` with actionable `CRITICAL`, `HIGH`, or `MEDIUM` visual defects, run **at most 1 bounded visual-recovery pass**:
     - Delegate to `hydrogen-critic` (`PHASE = audit`) with the Final Visual Report and concrete `TARGET` paths. (`NEEDS_VISUAL_CHECK` is **disallowed** during Step 5—`hydrogen-critic` must return `NEEDS_WORK` or `CLEAN`.)
     - If `hydrogen-critic` returns actionable fixes, delegate to `hydrogen-improver` (`PHASE = audit`) to patch them.
     - If `hydrogen-improver` modified files: when `LOOP_MODE = build` and a dependency manifest was modified, apply the Step 2.3 verified manifest re-install rule inside `OUTPUT_DIR` first (if re-install fails, skip re-verification and the final re-sweep and report the install failure honestly in Step 6); then re-run verification checks (if applicable, scoped to `OUTPUT_DIR` when `LOOP_MODE = build`). **Only** if re-verification passes (or verification was `SKIPPED`), rebuild/restart non-HMR apps as needed and run **1 final re-sweep** (`full-sweep`) to confirm; otherwise, skip the final re-sweep and report the verification failure honestly in Step 6. Do NOT loop again—report the final visual verdict honestly in Step 6.
2. **Unconditional Pre-Final-Report Cleanup (runs regardless of `SCREEN_MODE`)**: Whenever any visual sweep or on-demand visual check ran during the session (even when `SCREEN_MODE = false`), cleanly tear down any dev server or background app instance started for screening (via `manage_task`, targeted `kill` on macOS/Linux, or `taskkill /PID <pid> /T /F` / `Stop-Process -Id <pid>` on Windows—never broad process-name kills) and remove the per-run scratch directory (`rm -rf <dir>` on macOS/Linux or `Remove-Item -LiteralPath <dir> -Recurse -Force` on Windows, unless the user explicitly requested retaining screenshots) before proceeding to Step 6.

## 6. Final Report
Output a tight summary:
- **Mode**: `{SKILL_TAG}` (`LOOP_MODE = {LOOP_MODE}`, `SCREEN_MODE = {SCREEN_MODE}`)
- **Rounds Run**: `{completed}/{MAX_LOOPS}` (+ Recovery pass if triggered)
- **Built Project *(for `build` runs)***: Output directory, chosen stack, key entrypoints, and exact commands to install/run/dev/test
- **Added / Overhauled *(for `add` / `recreate` runs)***: New features, UI components/overhauls, or test suites created and wired
- **Learned & Integrated *(for `CritBet-Learn` runs)***: Promoted lessons and exact CritBet files updated, plus any skipped/filtered project-only or sensitive items
- **Key Improvements**: Top concrete fixes and hardening changes across rounds (grouped by primary niche and any cross-cutting fixes)
- **Disputed / Skipped (if any)**: Findings skipped by `hydrogen-improver` with factual reasons
- **Visual Screening *(if `SCREEN_MODE = true` or any on-demand visual checks ran)***: Initial sweep verdict/findings, count of on-demand checks run, final sweep verdict (+ visual-recovery pass if triggered), and concise AAA Game Studio / Flagship Enterprise visual bar assessment (or `SKIPPED (no runnable UI surface detected)` / `BLOCKED`)
- **Verification**: Exact commands run and `PASS` / `FAIL` / `SKIPPED (no automated checks detected)` status (with remaining errors if failed)
