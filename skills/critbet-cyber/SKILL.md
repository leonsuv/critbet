---
name: critbet-cyber
description: "Audit & fix security flaws: auth/authz, injection, XSS/SSRF, secrets hygiene, and hardening (plus cross-cutting defects). Usage: /critbet-cyber [N] [scope] [--force]"
---

# CritBet Cybersecurity Specialist (`SKILL_TAG = CritBet-Cyber`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

## Primary Niche Focus (`cyber`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **security and defensive hardening**:
- Injection vulnerabilities: SQLi, shell/command injection (unquoted variables, unsafe `eval`/`exec`), XSS, SSTI, path traversal, prototype pollution.
- AuthN/AuthZ and access control: missing auth checks, IDOR, privilege escalation, CSRF, SSRF, open redirects, insecure deserialization.
- Secrets, crypto, and surface hardening: hardcoded credentials/tokens, secret leakage in logs/errors, weak crypto/PRNG, unsafe temp files or permissions, missing security headers/CORS/CSP, and unpinned/risky dependencies or CI permissions.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `cyber` (such as logic bugs, broken features, UI/a11y flaws, or repo issues), it **must still report them** tagged by category (e.g., `**[HIGH][bug]**`, `**[MEDIUM][feat]**`), and `hydrogen-improver` must fix them too.
