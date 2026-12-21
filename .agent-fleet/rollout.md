# Rollout

> **2026-12-21: changeover done.** Tennis bots deleted 2026-12-18; K2, Builder and Verifier retired
> 2026-12-21. Board replaced the Relay app, and Fleet the Agent Fleet app. The changeover section
> below is history. Live state: `roster.md` (generated from `fleet.ts`).

Two tracks: the **phases** that grow the fleet from 5 to 12 bots (from the spec §5), and the
**changeover** from the legacy bots (Ava, K2, Builder, Verifier) to the V1 bots. Roles, not names;
see `roster.md`.

## Where we are (2026-12-18)

| Step | Status |
|---|---|
| V1 manuals written and published (Grokbot via GitHub, Devin via `pruett` plugin v0.4.1) | ✅ |
| Legacy manuals restored so K2/Builder/Verifier keep working (`SuppleCo/ai-tools` PR #25) | ✅ |
| 5 V1 bots created next to the legacy bots | ✅ |
| Relay: chief-of-staff, shaper, tech-lead registered and round-trip tested | ✅ |
| Tech-lead Memory Drive bootstrapped | ✅ |
| OKRs stored in `tools.memory` (scope `work`) | ⏸ paused: none written down; Franklin gathers them |
| First real low-risk ticket end to end (tech-lead → builder → verifier → Kevin merges) | ⬜ |
| Naming theme re-decided: Shoulders of Giants (`naming.md`) | ✅ |
| Giants manuals for the 5 V1 roles and setup stubs; plugin v0.5.0 merged (`SuppleCo/ai-tools` PR #30) | ✅ |
| Fleet as code: `.agent-fleet/fleet.ts`, `dot agent-fleet render` | ✅ |
| Recreate the V1 bots under Giants names side by side (all 5 created, Relay tested 2026-12-18) | ✅ |
| Shadow period: low-risk tickets through Aristotle; Franklin takes the Dawn Brief and Socrates the sweeps; then retire the tennis bots | ✅ legacy bots retired 2026-12-21 |
| Phase 2 and 3 manuals: all 7 written (Darwin, Edison, Herodotus, Pythagoras, Hammurabi, Gutenberg, Euclid) | ✅ |
| Shared ledger + envelope | ✅ replaced by Board's threads and append-only log (`tools.board.log`, `queryLog`) |
| Create the 7 Phase 2/3 bots (Kevin chose to build the whole team now, 2026-12-18); merger in shadow mode, kill switch `fleet/merger/autonomy` = `shadow` | ✅ all 7 created (2026-12-18) |

## Giants rename (tennis → Giants)

Same side-by-side method as below, one role at a time: write `bot-<giant>` (copy of the tennis
manual with the new name and handle), publish, create the new bot next to the tennis one, register
its Relay handle, run the round trip, move schedules and triggers, then retire the tennis bot and its
handle. Suggested order: Aristotle, Archimedes and Turing together (the Devin triad), then Franklin
(so the tech lead's "needs Kevin" route moves once), then Socrates. While both exist, manuals must
name the live handle for each role; `roster.md` "Live today as" is the source of truth.

## Changeover: side by side, never disruptive (done 2026-12-21)

The legacy bots keep running unchanged while the new ones prove themselves. Both Devin triads load
the same `pruett` plugin, which carries both sets of manuals, and the shared `sdlc-*` skills accept
either tech lead ("Federer or K2").

1. **Create the new bots next to the old ones**; never rename in place. Bot-to-Bot: the new tech
   lead reaches only the new builder and verifier.
2. **Relay:** register the new handles; leave `k2-devin` (and `ava-grok`) as they are.
3. **Bootstrap** the new tech lead's Memory Drive (`setup/devin.md`). Copy anything durable from
   K2's Memory Drive (`org/repos.md`, `org/channels-and-linear.md`, `learnings/*`) by hand, not by
   letting both bots write the same files.
4. **Split intake, don't share it:** existing tickets and triggers stay on K2 and Ava. The new tech
   lead takes only tickets Kevin hands it directly or that come over Relay. No ticket goes to both.
5. **Shadow period:** 3–5 low-risk tickets through the new tech lead; compare with K2 on plan
   quality, PR quality, verifier catches, and pings to Kevin. Sampras runs the Dawn Brief for about
   a week next to Ava's.
6. **Cut over triggers one at a time:** Linear assignment → weekly `sdlc-learn` → Slack, from K2 to
   the tech lead; Ava's schedules to the chief of staff. Pause each legacy bot once it has no open
   work.
7. **Retire:** remove `k2-devin` and `ava-grok` from Relay; delete `bot-k2`, `bot-builder`,
   `bot-verifier` from `.plugins/devin/skills`; drop the "or K2" wording from `.skills/sdlc-*`
   (`dot skills sync`); publish.

## Phases (from the spec §5)

> **2026-12-21: all phases live at once** (`decisions.md`). The exit gates below are no longer
> gates; they are the scorecard Darwin reports on. Merge autonomy still follows Gutenberg's
> kill switch.

### V1: core (5 bots), live
chief-of-staff (text Dawn Brief, reads Mixpanel itself), shaper (draft-only), tech-lead, builder,
verifier. Kevin merges.

**Exit gate:** 10 working days and 10 completed tickets with revision-pinned PRDs and audited
trails; replay and stale-evidence tests pass; Kevin talks to at most 2 bots a day and marks at least
8 of 10 Dawn Briefs 👍.

### V2: expansion (+6 bots, fleet-coach first)
fleet-coach (builds eval gates from V1 ledger history) → hill-climber → scribe → analyst →
lintsmith → merger (shadow/propose-only). The shaper graduates to posting on its own within
delegated scope.

**Exit gate, per auto-merge risk class:** 20 consecutive shadow merge decisions matching Kevin's
call (at least 5 blocked or adversarial cases, 0 false allows), kill-switch and rollback drills,
complete analytics audits. Any failure resets that class's streak.

### V3: earned autonomy (+1 bot, voice)
prover (TLA+ on one retry/idempotency workflow first), merger bounded auto-merge on allowlisted
reversible risk classes, chief-of-staff spoken Dawn Brief by phone.
Escaped failures or T+24h analyst misses suspend autonomy for that risk class.

## Plumbing still to build (spec §5 V1 day-1 checklist)

- Replay tests: drop an ack, duplicate and reorder messages, confirm a stale `prd_rev` is blocked.
- Slack permission test: ask a non-chief-of-staff bot to DM Kevin; it must fail.
