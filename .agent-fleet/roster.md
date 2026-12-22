# Roster

The tables here are generated from [`fleet.ts`](fleet.ts) by `dot agent-fleet render`: edit that file,
not the tables. A rename there reaches the manuals, stubs and docs at once; the bots' display names
and Board registrations are still changed by hand.

Board handles follow `<name>-<platform>`. Status as of 2026-12-21.

## The 12 roles

Theme: **Shoulders of Giants** (locked 2026-12-18; rules in `naming.md`). The V1 bots are still live
under their tennis names until each is recreated under its Giants name (`rollout.md`).

<!-- fleet:roster -->
| Role id | Title | Role | Platform | Name | Board handle | Manual | Phase | Status | Live today as |
|---|---|---|---|---|---|---|---|---|---|
| `chief-of-staff` | Wingman | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | Grokbot | **Franklin** | `franklin-grok` | `bot-franklin` | V1 | Live 2026-12-18; Board round trip passed; Dawn Brief scheduled 2026-12-22 (weekdays 8:45am ET) |  |
| `shaper` | Shaper | Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only) | Grokbot | **Socrates** | `socrates-grok` | `bot-socrates` | V1 | Live 2026-12-18; Board round trip and Slack refusal test passed; hourly sweep and 8:30am ranked list scheduled 2026-12-22 |  |
| `tech-lead` | Lead | Tech lead, single writer of the Living PRD, orchestrates builder and verifier | Devin | **Aristotle** | `aristotle-devin` | `bot-aristotle` | V1 | Moved to Engineering 2026-12-22; Board round trip and bootstrap passed; Friday sdlc-learn automation created |  |
| `builder` | Builder | Implements one task, opens the PR | Devin | **Archimedes** | `archimedes-devin`¹ | `bot-archimedes` | V1 | Recreated in Engineering 2026-12-22: readiness and dry dispatch passed (`agent_ro`, Function-Health git ok) |  |
| `verifier` | Verifier | Independent runtime/visual verification, merge-readiness verdict | Devin | **Turing** | `turing-devin`¹ | `bot-turing` | V1 | Recreated in Engineering 2026-12-22: readiness and dry dispatch passed (`agent_ro`, Function-Health git ok) |  |
| `fleet-coach` | Coach | Fleet meta-learning and agent evals: grades and improves the bots themselves | Devin | **Darwin** | `darwin-devin` | `bot-darwin` | V2 (first) | Moved to Engineering 2026-12-22; Board round trip passed; daily scan and Friday retro automations created |  |
| `hill-climber` | Optimizer | Codebase/product eval harnesses; hill-climbs components against metrics | Devin | **Edison** | `edison-devin`¹ | `bot-edison` | V2 | Recreated in Engineering 2026-12-22; readiness check via Aristotle passed |  |
| `scribe` | Scribe | Silent meeting notetaker (Roam): joins, listens, records decisions, owners, action items | Grokbot | **Herodotus** | `herodotus-grok` | `bot-herodotus` | V2 | Created 2026-12-18; Board migration ready; Roam returns 403 until a Roam admin approves the token; hourly schedule paused until then |  |
| `analyst` | Analyst | Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h) | Grokbot | **Galileo** | `galileo-grok` | `bot-galileo` | V2 | Renamed from Pythagoras 2026-12-19; `galileo-grok` registered in Board and round trip passed 2026-12-21 |  |
| `lintsmith` | Lintsmith | Turns repeated review critiques into lint/CI rules; weekly staleness sweep | Devin | **Hammurabi** | `hammurabi-devin`¹ | `bot-hammurabi` | V2 | Recreated in Engineering 2026-12-22; readiness via Aristotle and Bot-to-Bot from Darwin passed; Monday stale-sweep automation created |  |
| `merger` | Merger | Merge queue, deploy window, canary and rollback | Devin | **Gutenberg** | `gutenberg-devin`¹ | `bot-gutenberg` | V2 shadow → V3 bounded auto | Recreated in Engineering 2026-12-22, shadow mode; read-only readiness check passed (autonomy `shadow`, staging releases readable) |  |
| `prover` | Prover | Formal verification (TLA+, Lean) and Kevin's tutor for it | Devin | **Euclid** | `euclid-devin`¹ | `bot-euclid` | V3 | Recreated in Engineering 2026-12-22; readiness check via Aristotle passed; TLA+ and Lean not preinstalled |  |
<!-- /fleet:roster -->

Kevin is **Newton** ("If I have seen further, it is by standing on the shoulders of Giants"). No bot
takes that name.

¹ Not registered in Board: only the tech lead gives it work over Devin Bot-to-Bot, and its manual
forbids `tools.board.*`, so it can't reply over Board.

Not a bot: **Mnemosyne**, the shared append-only ledger in Executor (`tools.memory.*` +
Board's log, `tools.board.log`).

## Legacy bots (running in parallel until retired; see `rollout.md`)

The tennis-named V1 bots become legacy too once their Giants replacements are live.

<!-- fleet:legacy -->
| Old bot | Replaced by | Board handle | Manual | Status |
|---|---|---|---|---|
| Sampras (Grokbot) | `chief-of-staff` | `sampras-grok` | none in repo | Deleted 2026-12-18 at cutover |
| McEnroe (Grokbot) | `shaper` | `mcenroe-grok` | none in repo | Deleted 2026-12-18 at cutover |
| Federer (Devin) | `tech-lead` | `federer-devin` | none in repo | Deleted 2026-12-18 at cutover |
| Alcaraz (Devin) | `builder` | `alcaraz-devin` | none in repo | Deleted 2026-12-18 at cutover |
| Djokovic (Devin) | `verifier` | `djokovic-devin` | none in repo | Deleted 2026-12-18 at cutover |
| Ava (Grokbot) | `chief-of-staff` | `ava-grok` | none in repo | `ava-grok` removed from Relay 2026-12-18; bot likely deleted |
| K2 (Devin) | `tech-lead` | `k2-devin` | none in repo | Retired 2026-12-21 |
| Builder (Devin) | `builder` | — | none in repo | Retired 2026-12-21 with K2 |
| Verifier (Devin) | `verifier` | — | none in repo | Retired 2026-12-21 with K2 |
<!-- /fleet:legacy -->

## Naming history

Greek mythology (council, 2026-12-17) → tennis players (2026-12-17) → **Shoulders of Giants**
(2026-12-18). Why each changed: `naming.md` and `decisions.md`.
