# Roster

The tables here are generated from [`fleet.ts`](fleet.ts) by `dot agent-fleet render`: edit that file,
not the tables. A rename there reaches the manuals, stubs and docs at once; the bots' display names
and Relay registrations are still changed by hand.

Relay handles follow `<name>-<platform>`. Status as of 2026-12-18.

## The 12 roles

Theme: **Shoulders of Giants** (locked 2026-12-18; rules in `naming.md`). The V1 bots are still live
under their tennis names until each is recreated under its Giants name (`rollout.md`).

<!-- fleet:roster -->
| Role id | Title | Role | Platform | Name | Relay handle | Manual | Phase | Status | Live today as |
|---|---|---|---|---|---|---|---|---|---|
| `chief-of-staff` | Chief of Staff | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | Grokbot | **Franklin** | `franklin-grok` | `bot-franklin` | V1 | Created 2026-12-18; Relay round trip passed; Dawn Brief stays on Sampras until proven | Sampras `sampras-grok` |
| `shaper` | Shaper | Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only) | Grokbot | **Socrates** | `socrates-grok` | `bot-socrates` | V1 | Created 2026-12-18; Relay round trip and Slack refusal test passed; sweeps stay on McEnroe until proven | McEnroe `mcenroe-grok` |
| `tech-lead` | Lead | Tech lead, single writer of the Living PRD, orchestrates builder and verifier | Devin | **Aristotle** | `aristotle-devin` | `bot-aristotle` | V1 | Created 2026-12-18; Relay round trip and bootstrap passed | Federer `federer-devin` |
| `builder` | Builder | Implements one task, opens the PR | Devin | **Archimedes** | `archimedes-devin`¹ | `bot-archimedes` | V1 | Created 2026-12-18; quick check passed | Alcaraz `alcaraz-devin` |
| `verifier` | Verifier | Independent runtime/visual verification, merge-readiness verdict | Devin | **Turing** | `turing-devin`¹ | `bot-turing` | V1 | Created 2026-12-18; quick check passed | Djokovic `djokovic-devin` |
| `fleet-coach` | Coach | Fleet meta-learning and agent evals: grades and improves the bots themselves | Devin | **Darwin** | `darwin-devin` | `bot-darwin` | V2 (first) | Manual and stub ready; bot not created |  |
| `hill-climber` | Optimizer | Codebase/product eval harnesses; hill-climbs components against metrics | Devin | **Edison** | `edison-devin`¹ | `bot-edison` | V2 | Manual and stub ready; bot not created |  |
| `scribe` | Scribe | Silent meeting notetaker (Roam): joins, listens, records decisions, owners, action items | Grokbot | **Herodotus** | `herodotus-grok` | `bot-herodotus` | V2 | Created 2026-12-18; Relay round trip and appendLedger passed; Roam returns 403 until a Roam admin approves the token; hourly schedule paused until then |  |
| `analyst` | Analyst | Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h) | Grokbot | **Pythagoras** | `pythagoras-grok` | `bot-pythagoras` | V2 | Created 2026-12-18; Relay round trip, Mixpanel read and appendLedger passed |  |
| `lintsmith` | Lintsmith | Turns repeated review critiques into lint/CI rules; weekly staleness sweep | Devin | **Hammurabi** | `hammurabi-devin`¹ | `bot-hammurabi` | V2 | Created 2026-12-18; manual loads from the pruett plugin (0.6.0) |  |
| `merger` | Merger | Merge queue, deploy window, canary and rollback | Devin | **Gutenberg** | `gutenberg-devin`¹ | `bot-gutenberg` | V2 shadow → V3 bounded auto | Created 2026-12-18; manual loads from the pruett plugin (0.6.0) |  |
| `prover` | Prover | Formal verification (TLA+, Lean) and Kevin's tutor for it | Devin | **Euclid** | `euclid-devin`¹ | `bot-euclid` | V3 | Created 2026-12-18; manual loads from the pruett plugin (0.6.0) |  |
<!-- /fleet:roster -->

Kevin is **Newton** ("If I have seen further, it is by standing on the shoulders of Giants"). No bot
takes that name.

¹ Register in Relay only if wanted; nothing should dispatch to it: only the tech lead gives it work,
and its manual forbids `tools.relay.*`, so it can't reply over Relay.

Not a bot: **Mnemosyne**, the shared append-only ledger in Executor (`tools.memory.*` +
`tools.relay.*` history).

## Legacy bots (running in parallel until retired; see `rollout.md`)

The tennis-named V1 bots become legacy too once their Giants replacements are live.

<!-- fleet:legacy -->
| Old bot | Replaced by | Relay handle | Manual | Status |
|---|---|---|---|---|
| Sampras (Grokbot) | `chief-of-staff` | `sampras-grok` | `.plugins/grokbot/skills/bot-sampras` | Running until Franklin is proven |
| McEnroe (Grokbot) | `shaper` | `mcenroe-grok` | `.plugins/grokbot/skills/bot-mcenroe` | Running until Socrates is proven |
| Federer (Devin) | `tech-lead` | `federer-devin` | `.plugins/devin/skills/bot-federer` | Running until Aristotle is proven |
| Alcaraz (Devin) | `builder` | `alcaraz-devin` | `.plugins/devin/skills/bot-alcaraz` | Running until Archimedes is proven |
| Djokovic (Devin) | `verifier` | `djokovic-devin` | `.plugins/devin/skills/bot-djokovic` | Running until Turing is proven |
| Ava (Grokbot) | `chief-of-staff` | `ava-grok` | none in repo | `ava-grok` no longer in Relay (2026-12-18); bot likely deleted |
| K2 (Devin) | `tech-lead` | `k2-devin` | `.plugins/devin/skills/bot-k2` | Running; owns existing tickets and triggers |
| Builder (Devin) | `builder` | — | `.plugins/devin/skills/bot-builder` | Running under K2 |
| Verifier (Devin) | `verifier` | — | `.plugins/devin/skills/bot-verifier` | Running under K2 |
<!-- /fleet:legacy -->

## Naming history

Greek mythology (council, 2026-12-17) → tennis players (2026-12-17) → **Shoulders of Giants**
(2026-12-18). Why each changed: `naming.md` and `decisions.md`.
