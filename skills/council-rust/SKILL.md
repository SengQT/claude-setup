---
name: council-rust
description: The council orchestrator with a Rust seat added - everything council does (graphify map, the task, parallel deslop / thermo-nuclear / architecture / unslop / modern-web / security / agent-safety / honeypot review, conflict rulings), plus rust-anything to find measured hot paths and port them to Rust one gated unit at a time. Use instead of council when the user wants Rust in the loop - "council-rust", "council with rust", "make it faster with Rust", "port the slow part to Rust", or a council task on code where speed is the complaint.
---

# Council, Rust edition

Follow `../council/SKILL.md` exactly, with the paths resolved from that folder, plus the Rust seat below.
Everything there (sizing, seats, read-only rule, precedence ladder, approval gates) still holds.

## The Rust seat

| Read | Seat it when | Mode inside the council |
|---|---|---|
| `../rust-anything/SKILL.md` | The user asked for Rust, speed is the complaint, or the task touches a loop or parser that runs on large inputs | Measure first: `profile` / `analyze` (rust-anything MCP tools or CLI). Return the units worth porting, each with its measured share of runtime |

It runs as a read-only seat in step 4 like the others. Porting is the chair's job, after step 6:

1. Port only units the profile shows hot and CPU-bound. Disk-, network- or database-bound code
   stays as it is: Rust will not make waiting faster.
2. The user asked for Rust: port the recommended units. Otherwise: list them as proposals and ask.
   A whole-app rewrite (`whole-app.md`) always needs the user's yes.
3. Port on the code the council already cleaned, following rust-anything's loop
   (analyze, bridge, record, port, build, diff, shadow, gate) and `rules`. A unit is done only when `gate` passes.
4. Re-seat on the Rust diff: security (every `unsafe` block, FFI boundary and input parse), deslop,
   thermo-nuclear. Not unslop or modern-web.

## Extra rulings

| Clash | Ruling |
|---|---|
| Rust seat vs any other seat | Other fixes first, the port last, on the cleaned code |
| deslop or thermo-nuclear wants to rewrite rust-anything's bridge, recordings or generated files | Leave them; review only the hand-written port in `src/port.rs` and its callers |
| The port changes behavior | `diff` / `gate` decides; a failing gate means the port is reverted, never the recording edited to match |

## Report additions

Per ported unit: measured before and after (`bench`), gate result. Units proposed but not ported, and why.
