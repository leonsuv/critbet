---
name: critbet-seo
description: "Audit & fix technical SEO: metadata, semantic HTML, JSON-LD structured data, crawlability, and Core Web Vitals (plus cross-cutting defects). Usage: /critbet-seo [N] [scope] [--force]"
---

# CritBet SEO Specialist (`SKILL_TAG = CritBet-SEO`, `LOOP_MODE = audit`)

Before starting Round 1, read [core-loop.md](../critbet/references/core-loop.md) and follow every step of the shared orchestration engine.

## Primary Niche Focus (`seo`)
Instruct `hydrogen-critic` to focus heavily (~80%+ depth) on **technical SEO and search discoverability**:
- Metadata completeness and hygiene: unique `<title>`, compelling `<meta name="description">`, canonical URLs, `hreflang` (when multilingual), Open Graph / Twitter cards, and web manifest/icons.
- Semantic HTML and crawlability: single `<h1>` per page, clean heading hierarchy, landmark elements (`<main>`, `<nav>`, `<article>`), descriptive image `alt` text, crawlable `<a href>` navigation, `robots.txt`, and XML sitemaps.
- Structured data and Core Web Vitals: valid JSON-LD schema, SSR/prerendering for indexable pages, explicit media dimensions (CLS), LCP image prioritization, and avoiding render-blocking assets.

## Cross-Cutting Rule
If `hydrogen-critic` spots genuine `CRITICAL`, `HIGH`, or `MEDIUM` defects outside `seo` (such as UI/a11y regressions, security headers/XSS issues, or functional bugs), it **must still report them** tagged by category (e.g., `**[HIGH][ui]**`, `**[HIGH][bug]**`), and `hydrogen-improver` must fix them too.
