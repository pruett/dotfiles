# Roster

The one place bot **names** live. Everything else in `.agent-fleet/` refers to bots by **role id**, so a
rename touches this table, the platform manuals, the Relay handles, and the bots' display names, and
nothing else.

Relay handles follow `<name>-<platform>`. Status as of 2026-12-18.

## The 12 roles

| Role id | Role | Platform | Current name | Relay handle | Manual | Phase | Status |
|---|---|---|---|---|---|---|---|
| `chief-of-staff` | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | Grokbot | Sampras | `sampras-grok` | `.plugins/grokbot/skills/bot-sampras` | V1 | **Live**, Relay tested |
| `shaper` | Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only) | Grokbot | McEnroe | `mcenroe-grok` | `.plugins/grokbot/skills/bot-mcenroe` | V1 | **Live**, Relay tested |
| `tech-lead` | Tech lead, single writer of the Living PRD, orchestrates builder and verifier | Devin | Federer | `federer-devin` | `.plugins/devin/skills/bot-federer` | V1 | **Live**, Relay tested |
| `builder` | Implements one task, opens the PR | Devin | Alcaraz | `alcaraz-devin`¹ | `.plugins/devin/skills/bot-alcaraz` | V1 | **Live** |
| `verifier` | Independent runtime/visual verification, merge-readiness verdict | Devin | Djokovic | `djokovic-devin`¹ | `.plugins/devin/skills/bot-djokovic` | V1 | **Live** |
| `fleet-coach` | Fleet meta-learning and agent evals: grades and improves the bots themselves | Devin | Agassi | `agassi-devin` | — | V2 (first) | Planned |
| `hill-climber` | Codebase/product eval harnesses; hill-climbs components against metrics | Devin | Nadal | `nadal-devin` | — | V2 | Planned |
| `scribe` | Passive meeting notetaker (Roam): decisions, owners, action items | Grokbot | Murray | `murray-grok` | — | V2 | Planned |
| `analyst` | Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h) | Grokbot | Năstase | `nastase-grok` | — | V2 | Planned (V1: Sampras reads Mixpanel itself) |
| `lintsmith` | Turns repeated review critiques into lint/CI rules; weekly staleness sweep | Devin | Roddick | `roddick-devin` | — | V2 | Planned |
| `merger` | Merge queue, deploy window, canary and rollback | Devin | Laver | `laver-devin` | — | V2 shadow → V3 bounded auto | Planned |
| `prover` | Formal verification (TLA+, Lean) and Kevin's tutor for it | Devin | Borg | `borg-devin` | — | V3 | Planned |

¹ Registered in Relay, but nothing should dispatch to it: only the tech lead gives it work, and its
manual forbids `tools.relay.*`, so it can't reply over Relay.

Not a bot: **Mnemosyne**, the shared append-only ledger in Executor (`tools.memory.*` +
`tools.relay.*` history).

## Legacy bots (running in parallel until retired; see `rollout.md`)

| Old bot | Replaced by | Relay handle | Manual | Status |
|---|---|---|---|---|
| Ava (Grokbot) | `chief-of-staff` | `ava-grok` | none in repo | Kevin may have deleted it (2026-12-18, unconfirmed); if so, remove `ava-grok` from Relay |
| K2 (Devin) | `tech-lead` | `k2-devin` | `.plugins/devin/skills/bot-k2` | Running; owns existing tickets and triggers |
| Builder (Devin) | `builder` | — | `.plugins/devin/skills/bot-builder` | Running under K2 |
| Verifier (Devin) | `verifier` | — | `.plugins/devin/skills/bot-verifier` | Running under K2 |

## Naming

Current theme: tennis players, locked 2026-12-17 (Kevin wanted names he recognizes). Under review on
2026-12-18 for something more professional and timeless; options in `naming.md`. The original Greek
mapping is in `council/FINAL_FLEET_SPEC.md` §0.
