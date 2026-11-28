# CritBet Audit Modules

Every module defines a primary domain lens. All modules follow the **Cross-Cutting Rule**: prioritize the active module(s) deeply, but never ignore a real `CRITICAL`, `HIGH`, or `MEDIUM` defect outside the active niche—tag cross-cutting findings clearly (e.g., `[HIGH][bug]`) and fix them too.

> **Greenfield Framing (`LOOP_MODE = build` Round 1)**: During `Architect & Scaffold`, `hydrogen-architect` and `hydrogen-builder` treat every applicable module below as a **proactive design requirement** to bake into the initial Architecture Blueprint and scaffold from day one (skipping non-applicable modules such as `ui`/`seo` on headless tools). During Rounds 2+ (`Harden & Polish`), `hydrogen-critic` and `hydrogen-improver` apply these same modules as ruthless defect-hardening lenses.

## 1. `feat` — Features & Product Completeness
- Missing requirements, half-wired flows, dead UI triggers, stubbed handlers, or broken end-to-end paths.
- User-facing ergonomics, CLI/API usability, clear error messages, sensible defaults, idempotency, and reversibility (`--dry-run`, undo/reset where applicable).
- Missing validation on user inputs, incomplete edge-case UX (empty states, loading states, cancellation, retry).

## 2. `cyber` — Cybersecurity & Hardening
- Injection flaws (SQLi, command/shell injection, XSS, SSTI, path traversal, unquoted shell variables).
- AuthN/AuthZ gaps, privilege escalation, broken access controls, CSRF, SSRF, insecure deserialization, open redirects.
- Secret exposure (hardcoded keys/tokens, secrets logged or committed), weak crypto/randomness, missing TLS/CORS/CSP/security headers, unsafe file permissions or temp files, supply-chain/dependency risks.

## 3. `bug` — Correctness & Reliability
- Logic bugs, off-by-one/boundary errors, null/undefined dereferences, broken invariants, and type/contract mismatches.
- Concurrency/async hazards (race conditions, deadlocks, unhandled promise rejections, stale closures, non-atomic writes, re-entrancy bugs).
- Silent error swallowing, resource/memory/FD/timer leaks, and infinite loops. (For deep hot-path optimization, use `perf`.)

## 4. `ui` — UI, UX & Accessibility (AAA Game Studio / Flagship Enterprise Standard)
- **AAA / Flagship Enterprise Visual Bar**: Evaluate every surface against AAA game studio / flagship enterprise craft—instant visual hierarchy, disciplined typography scale and spacing rhythm, crisp alignment, intentional surface depth/elevation, cohesive iconography, legible dark/light theme contrast, and zero amateur/template/cluttered look.
- **Interactive Control & Flow Coverage**: Audit every accessible page/view, dropdown/select, text edit box, menu, option, checkbox/toggle, modal/drawer, button, canvas/render, and end-to-end user flow for overflow/clipping, responsive breakpoints, hover/focus-visible/active/disabled/loading/error states, keyboard navigation, focus traps, ARIA semantics, and screen-reader labels.
- **Polish & Live Visual Screening (`--screen`)**: Eliminate confusing microcopy, layout shift (CLS), janky transitions, and inconsistent component patterns; when `--screen` is enabled (or via on-demand `Visual Check Request`), verify rendered screens and interactive states live with `hydrogen-screen` / `browser`.

## 5. `seo` — Technical SEO & Discoverability
- Document metadata (`<title>`, `<meta name="description">`, canonical URLs, `hreflang`, Open Graph / Twitter cards, favicon/manifest).
- Semantic HTML structure (single `<h1>`, logical heading hierarchy, `<main>`/`<nav>`/`<article>`, descriptive `alt` text, crawlable `<a href>` links).
- Structured data (JSON-LD schema validity), `robots.txt`, XML sitemaps, SSR/prerendering for indexable content, and Core Web Vitals signals (LCP image priority, lazy loading, CLS dimensions).

## 6. `github` — Repository Craft & Maintainer Hygiene
- `README.md` clarity, scannability, accurate install/usage examples, working links/anchors, and authentic human-crafted presentation (no generic fluff or broken badges).
- Repository essentials: `LICENSE`, `.gitignore`, `.github/` workflows (CI, lint/test triggers, pinned action versions, least-privilege `permissions:`), issue/PR templates, `SECURITY.md` / `CONTRIBUTING.md` where appropriate.
- Release & git hygiene: no leaked build artifacts/secrets, reproducible scripts, accurate metadata/descriptions.

## 7. `test` — Test Coverage & Verification Quality
- Missing unit, integration, or regression tests for critical business logic, parsers, state transitions, and public API/CLI contracts.
- Uncovered edge cases: boundary values, error/retry paths, empty inputs, concurrency/async failure modes, and security-sensitive branches.
- Flaky, brittle, or meaningless tests (over-mocked assertions, sleep-based timing, missing failure-path checks, or shared mutable test state).

## 8. `perf` — Performance & Efficiency
- Algorithmic and hot-path bottlenecks: quadratic/exponential loops, redundant allocations/copies, repeated regex compilation, and uncached heavy computations.
- Data and I/O efficiency: N+1 queries, missing pagination/batching/streaming, synchronous/blocking I/O on hot paths, and unindexed lookups.
- Frontend/runtime latency: unnecessary re-renders, oversized bundles, unoptimized assets/imports, and main-thread jank.

## 9. `refactor` — Architecture & Maintainability
- High-leverage structural debt: god modules/functions, deep nesting, tangled coupling, duplicated logic across siblings, and leaky abstractions.
- Dead code, unused exports/dependencies, inconsistent naming/patterns, and overly complex control flow that hurts readability or extensibility.
- Behavior-preserving simplification: extract cohesive modules, clarify types/contracts, and reduce cognitive load without changing external behavior.
