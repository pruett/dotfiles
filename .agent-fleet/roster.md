# Roster

The one place bot **names** live. Everything else in `.agent-fleet/` refers to bots by **role id**, so a
rename touches this table, the platform manuals, the Relay handles, and the bots' display names, and
nothing else.

Relay handles follow `<name>-<platform>`. Status as of 2026-12-18.

## The 12 roles

Theme: **Shoulders of Giants** (locked 2026-12-18; rules in `naming.md`). The V1 bots are still live
under their tennis names until each is recreated under its Giants name (`rollout.md`).

| Role id | Role | Platform | Name | Relay handle | Manual | Phase | Status | Live today as |
|---|---|---|---|---|---|---|---|---|
| `chief-of-staff` | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | Grokbot | **Franklin** | `franklin-grok` | `bot-franklin` (to write) | V1 | Live as Sampras, Relay tested | Sampras `sampras-grok` |
| `shaper` | Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only) | Grokbot | **Socrates** | `socrates-grok` | `bot-socrates` (to write) | V1 | Live as McEnroe, Relay tested | McEnroe `mcenroe-grok` |
| `tech-lead` | Tech lead, single writer of the Living PRD, orchestrates builder and verifier | Devin | **Aristotle** | `aristotle-devin` | `bot-aristotle` (to write) | V1 | Live as Federer, Relay tested | Federer `federer-devin` |
| `builder` | Implements one task, opens the PR | Devin | **Archimedes** | `archimedes-devin`¹ | `bot-archimedes` (to write) | V1 | Live as Alcaraz | Alcaraz `alcaraz-devin` |
| `verifier` | Independent runtime/visual verification, merge-readiness verdict | Devin | **Turing** | `turing-devin`¹ | `bot-turing` (to write) | V1 | Live as Djokovic | Djokovic `djokovic-devin` |
| `fleet-coach` | Fleet meta-learning and agent evals: grades and improves the bots themselves | Devin | **Darwin** | `darwin-devin` | — | V2 (first) | Planned | |
| `hill-climber` | Codebase/product eval harnesses; hill-climbs components against metrics | Devin | **Edison** | `edison-devin` | — | V2 | Planned | |
| `scribe` | Passive meeting notetaker (Roam): decisions, owners, action items | Grokbot | **Herodotus** | `herodotus-grok` | — | V2 | Planned | |
| `analyst` | Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h) | Grokbot | **Pythagoras** | `pythagoras-grok` | — | V2 | Planned (V1: chief of staff reads Mixpanel itself) | |
| `lintsmith` | Turns repeated review critiques into lint/CI rules; weekly staleness sweep | Devin | **Hammurabi** | `hammurabi-devin` | — | V2 | Planned | |
| `merger` | Merge queue, deploy window, canary and rollback | Devin | **Gutenberg** | `gutenberg-devin` | — | V2 shadow → V3 bounded auto | Planned | |
| `prover` | Formal verification (TLA+, Lean) and Kevin's tutor for it | Devin | **Euclid** | `euclid-devin` | — | V3 | Planned | |

Kevin is **Newton** ("If I have seen further, it is by standing on the shoulders of Giants"). No bot
takes that name.

¹ Register in Relay only if wanted; nothing should dispatch to it: only the tech lead gives it work,
and its manual forbids `tools.relay.*`, so it can't reply over Relay.

Not a bot: **Mnemosyne**, the shared append-only ledger in Executor (`tools.memory.*` +
`tools.relay.*` history).

## Legacy bots (running in parallel until retired; see `rollout.md`)

The tennis-named V1 bots become legacy too once their Giants replacements are live.

| Old bot | Replaced by | Relay handle | Manual | Status |
|---|---|---|---|---|
| Ava (Grokbot) | `chief-of-staff` | `ava-grok` | none in repo | Kevin may have deleted it (2026-12-18, unconfirmed); if so, remove `ava-grok` from Relay |
| K2 (Devin) | `tech-lead` | `k2-devin` | `.plugins/devin/skills/bot-k2` | Running; owns existing tickets and triggers |
| Builder (Devin) | `builder` | — | `.plugins/devin/skills/bot-builder` | Running under K2 |
| Verifier (Devin) | `verifier` | — | `.plugins/devin/skills/bot-verifier` | Running under K2 |

## Naming history

Greek mythology (council, 2026-12-17) → tennis players (2026-12-17) → **Shoulders of Giants**
(2026-12-18). Why each changed: `naming.md` and `decisions.md`.
