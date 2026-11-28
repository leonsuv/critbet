---
name: critbet-build-api
description: "Build from scratch: backend API, microservice, or data service with clean contracts, auth/security, persistence, and tests. Usage: /critbet-build-api [N] [spec] [--dir <path>] [--force]"
---

# CritBet Greenfield API & Backend Builder (`SKILL_TAG = CritBet-Build-Api`, `LOOP_MODE = build`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and [modules.md](../critbet/references/modules.md) and follow every step of the shared orchestration engine (including `build`-mode argument parsing, safe `OUTPUT_DIR` resolution, toolchain probing, Round 1 `Architect & Scaffold`, Orchestrator-Owned Post-Scaffold Bootstrap, and Rounds 2+ `Harden & Polish`).

## Primary Focus (`feat` + `cyber` + `bug` + `perf` + `test`)
- **Round 1 (`Architect & Scaffold`, `hydrogen-architect` -> `hydrogen-builder`)**:
  - **Stack & Service Architecture**: Choose an idiomatic backend stack grounded in `PROJECT_SPEC` and detected local toolchains (e.g., TypeScript/Node, Python/FastAPI, Go `net/http`, Rust/Axum) with strict separation between transport/routes, validation/schemas, domain services, and storage adapters.
  - **API Contracts & Error Discipline**: Define explicit request/response schemas, consistent JSON error envelopes, accurate HTTP status codes, pagination/filtering where collections exist, idempotency on mutations where appropriate, and a `/health` (or `/healthz`) endpoint.
  - **Security-First Baseline**: Enforce strict input/schema validation, parameterized queries (zero SQL/command injection), safe authN/authZ boundaries (when auth is in scope), CORS/security headers, rate-limit/payload-size guards, `.env.example` (never hardcoded secrets), and non-leaking error responses.
  - **Reliability, Observability & Tests**: Include structured logging, graceful shutdown, clean resource/connection cleanup, automated unit + HTTP integration tests covering happy paths and failure/edge cases, `.gitignore`, and concise `README.md` with exact run/test/endpoint docs.
- **Rounds 2+ (`Harden & Polish`, `hydrogen-critic` -> `hydrogen-improver`, `PHASE = audit`)**:
  - Ruthlessly audit injection/auth/validation gaps, race conditions, unhandled async errors, N+1/blocking I/O bottlenecks, contract drift, and test coverage—fixing every `CRITICAL`, `HIGH`, and `MEDIUM` defect.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside the primary backend lenses (such as architectural coupling, repo hygiene issues, or broken OpenAPI/README docs), it **must still report them** tagged by category (e.g., `**[HIGH][refactor]**`, `**[HIGH][github]**`), and `hydrogen-improver` must fix them too.
