# Where this skill comes from

Combined on 2026-12-19 from three open-source skills. Each keeps its own license (files in this folder).

| Part | Source | Commit | License |
|---|---|---|---|
| `rules/` and the build invariants in SKILL.md | github.com/BehiSecc/VibeSec-Skill | 1d5b2af | Apache 2.0 |
| `quick-check/` | github.com/markpyvo/app-lockdown | 4ffac2a | MIT |
| `deep/` (unchanged copy of `skills/security-audit`) | github.com/cloudflare/security-audit-skill | ff8913c | MIT |

Not included: boring-security (github.com/Aayan15728/boring-security), a rewrite of the Cloudflare skill; one deep engine is enough.

Changes: the SKILL.md router and `quick-check/WORKFLOW.md` (app-lockdown's workflow with paths updated) are new. `deep/` is byte-for-byte upstream, so it can be updated by copying `skills/security-audit` over it again.
