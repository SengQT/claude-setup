---
name: security
description: One skill for all application security work - secure-coding rules while building, a fast 15-point vulnerability check with a plain-English report and approved fixes, security review of a diff/branch/PR, and full codebase audits. Use whenever the user writes or changes code that handles login, sessions, passwords, roles, database queries, API routes, webhooks, file uploads, redirects, outbound URL fetches, or user content rendered as HTML; and whenever they ask "is my app secure", "check for vulnerabilities", "security review", "audit this", "pen test the code", "lock it down", "before I launch", or want security issues found and fixed, even if they never say "security". Not for pure styling, copy, or layout edits, and not for testing live third-party sites.
---

# Security

Three modes share one goal: find and fix what an attacker could actually exploit, explain it in plain English, and never break the app while doing it. The user may not be a security person: say what an attacker gets first ("any employee can read other people's trips"), the technical detail second.

`SKILL_DIR` below is the folder that holds this file.

## Pick the mode

| The user is... | Mode | Read |
|---|---|---|
| writing or changing security-relevant code (auth, queries, routes, uploads, webhooks, redirects, rendering user content) | **Build** | the invariants below + the matching `rules/` files |
| asking "is it secure", "check for vulnerabilities", "lock it down", "before launch", or wanting issues found and fixed in their own app | **Quick check** | `quick-check/WORKFLOW.md` |
| asking for a review of one change: a diff, branch, commit range, or PR | **Diff review** | `deep/DIFF-REVIEW.md`, with `deep/` as the engine's `SKILL_DIR` |
| explicitly asking for a full, deep, comprehensive audit, a pen-test-style review, or report files | **Full audit** | `deep/SKILL.md` |
| asking a security question about one file, function, or bug | **Guidance** | the matching `rules/` file and, for depth, the matching `deep/` class file (`deep/ATTACK-CLASSES.md` and its companions); write no files |

When it's unclear between Quick check and Full audit, choose Quick check and offer the full audit at the end with its cost: a full audit runs 50 or more sub-agents and takes hours, which only makes sense for large or high-stakes code.

### Using the deep engine

`deep/` is an unchanged copy of Cloudflare's security-audit skill. Wherever its files say `$SKILL_DIR`, use `SKILL_DIR/deep` (the folder holding `deep/SKILL.md`), not this folder. Follow its own rules for sub-agents, network approval (the dependency check sends package names out only after the user agrees), and reports.

## Build mode

1. Find every surface the change touches and read the matching file before writing code, because the bypass lists there aren't repeated here:

   | Surface touched | File |
   |---|---|
   | Auth, sessions, JWT, OAuth, incoming webhook signatures, passwords, roles, IDOR, multi-tenancy, RLS, Server Actions, rate limiting | `rules/auth-and-access.md` |
   | User HTML/Markdown/SVG/PDF rendering, `postMessage`, CSP, CSRF, CORS, client-side secret leaks | `rules/client-and-browser.md` |
   | SQL/ORM queries, mass assignment, GraphQL, path traversal, command execution, SSTI, race conditions | `rules/server-and-data.md` |
   | Outbound webhooks, URL fetching (SSRF), redirects, file uploads, archives, XML parsing (XXE) | `rules/urls-files.md` |

2. Apply the invariants below without breaking the project's existing conventions. Where a rule conflicts with a convention the project chose on purpose (for example integer IDs already in the schema), keep the convention and mention the trade-off.
3. Before finishing, check the diff against the invariants. If the project has tests, add negative tests for new or changed routes: signed out, wrong user or role, invalid or extra fields.

### Invariants

- **Authorize at the data layer, not only in middleware.** Scope every read and write by the signed-in user or tenant (and the parent resource when nested). Never trust a client-supplied `userId`, `orgId`, or `role`.
- **Unauthorized lookups of one object return 404, not 403,** so IDs can't be enumerated. A role check on a whole screen may still return 403.
- **New tables that expose user records get non-guessable IDs** (UUIDv4, ULID, CUID2). Don't migrate existing integer keys unless asked.
- **Fail closed.** A missing token, a bad signature, an unset secret, or an unexpected role denies access; never fall through, never use a hardcoded fallback secret.
- **Secrets stay on the server.** Never in `NEXT_PUBLIC_*`, `VITE_*`, `REACT_APP_*`, client bundles, source maps, or SSR hydration data.
- **Allowlist writable fields.** Never pass a raw request body into a create or update.
- **Parameterize every query and command.** Allowlist identifiers that can't be parameters (`ORDER BY`, column and table names).
- **Validate input on the server** even when the client validates too.
- **Keep errors opaque.** Log details on the server; never return stack traces, SQL errors, or internal paths.
- **Baseline headers:** `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY` (or CSP `frame-ancestors 'none'`), `Referrer-Policy: strict-origin-when-cross-origin`, `Cache-Control: no-store` on sensitive responses, `Strict-Transport-Security` over HTTPS in production.
- **When unsure, take the stricter option** and say why in one comment.

## Rules for every mode

- **Static review of the user's own code.** Don't attack live sites or third-party systems. Reading code, config, and schema is the job; running the app locally is fine.
- **Never print a full secret.** File, line, and at most the first 4 characters. A leaked key must be rotated: removing it from code doesn't un-leak it. Tell the user which keys and where; you can't rotate them yourself.
- **Show the diff before changing code** and wait for approval, unless the user already said to go ahead or to "apply the rest". Security fixes can break login and data flows.
- **Smallest fix that uses the framework's own mechanism**; add a library only when there is no native option, and say so.
- **Run the project's checks after each fix** (typecheck, lint, build, tests) and report failures honestly.
- **Follow the repository's own rules** (CONTEXT.md, AGENTS.md, CLAUDE.md): branches, commit style, where certain code may live. Commit or push only when the user asks.
- **Never call the app "secure".** Say what was checked, found, fixed, and not covered. A clean result means "none of these were found".
- **Severity:** Critical = an anonymous attacker, now, major impact. High = any signed-in user, or one small precondition. Medium = weakens defenses or needs unusual conditions. Low = hygiene. When torn between two, pick the higher and say why.
