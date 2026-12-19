# Topology: who talks to whom

Roles, not names (see `roster.md`). The full design rationale is `council/FINAL_FLEET_SPEC.md`.

```text
                           Kevin
                             │  DM · @mention · 9am Dawn Brief
                             ▼
               ┌────────── chief-of-staff (Grokbot) ──────────┐
               │   the ONLY bot allowed to message Kevin      │
               └───┬───────────────┬───────────────┬──────────┘
          relay    │       relay   │       relay   │
                   ▼               ▼               ▼
             shaper (Grok)    scribe (Grok)   analyst (Grok)
                   │ relay: code probes before asking PMs
                   ▼
   ═══════════ Executor + Relay (the bridge) ═══════════
                   ▼
               tech-lead (Devin) ── "needs Kevin" ──► chief-of-staff (relay)
               │        ▲     │        ▲
   Bot-to-Bot  ▼ result │     ▼ result │   (one-way: only tech-lead assigns)
             builder ───┘   verifier ──┘
                ✗ ◄──── no link ────► ✗

   Later (V2/V3) under tech-lead: fleet-coach · hill-climber · lintsmith · merger · prover
```

## Channels

Generated from `channels` in `fleet.ts`; the interactive map is [`fleet.html`](fleet.html) (`dot agent-fleet open`).

<!-- fleet:channels -->
| From → To | Channel | Notes |
|---|---|---|
| Kevin → chief-of-staff | Slack DM, `@mention`, Grokbot chat | Replies go privately to Kevin; public posts only on "send it" |
| chief-of-staff → Kevin | Slack (Grokbot `Slack--suppco` connector) | Max 3 routine pings/day; P0, security/PII, blocking merge approvals are exempt |
| chief-of-staff ↔ shaper, tech-lead | Relay `dispatchToBot` / `postUpdate` | Chief of staff owns priorities; tech lead owns technical sequencing |
| shaper → tech-lead | Relay | Codebase probe before any PM question |
| shaper → chief-of-staff | Relay | Spec Readiness Memos for Kevin's approval (V1 draft-only); 8:30am ranked list |
| tech-lead → chief-of-staff | Relay | The 4 "needs Kevin" moments. Falls back to the tennis chief of staff, then Kevin, only if the chief of staff isn't in Relay |
| tech-lead → builder, verifier | Devin Bot-to-Bot | One-way. Workers return results in the conversation the tech lead started |
| verifier → builder | none | Send-backs go through the tech lead, which owns the 2-strike rule |
| tech-lead → merger, prover, hill-climber, lintsmith | Devin Bot-to-Bot | Merger after verifier `done` (shadow decision); prover for `invariant` PRDs; hill-climber for metric tickets; lintsmith on a 3rd repeated critique |
| fleet-coach → lintsmith | Devin Bot-to-Bot | Repeated critiques become rules |
| fleet-coach → chief-of-staff | Relay | Regressions (daily) and Friday upgrade PRs |
| fleet-coach ↔ tech-lead | Relay | Harness friction for the weekly retro |
| scribe → shaper | Relay | Meeting decisions that change a ticket |
| scribe → chief-of-staff | Relay | Kevin's action items, OKR evidence |
| analyst → chief-of-staff | Relay | 8:15am pulse; PII or revenue-event incidents (exempt from the ping budget) |
| analyst → tech-lead | Relay | Missing events or sample-ratio mismatches to fix |
| tech-lead or merger → analyst | Relay | A merged analytics change: schedule T+2h and T+24h audits |
| every bot → ledger | `tools.relay.appendLedger` (Relay hops are logged automatically) | Builder, hill-climber and prover don't call Relay; the tech lead logs for them. The verifier writes only its `evidence` rows and the lintsmith only its `lint_rule` rows |
| local harnesses (`claude-local`, `codex-local`) → any | Relay | For tests and takeover |
<!-- /fleet:channels -->

## Devin Bot-to-Bot settings

Generated from `usedBy` in `fleet.ts`: see the table in [`setup/devin.md`](setup/devin.md).

## Notification law (from the spec)

On Devin it's enforced by permissions; on Grokbot, connectors are shared by every bot, so it's
enforced by each manual's hard boundaries and checked by the Slack test in `setup/grokbot.md`.

1. Only the chief of staff can DM or `@mention` Kevin. Everyone else writes to their artifact
   (Linear, PR, PRD) and the ledger.
2. At most 3 routine interrupts a day outside the Dawn Brief. P0, production, PII or health-data
   incidents fire immediately.
3. Each interrupt carries a reversible default and one-tap reactions: ✅ go, ❌ stop, 👀 more, 💤 tomorrow.
4. Silence means success. The Dawn Brief ends with one fleet-health heartbeat line.
5. 👍/👎 on the brief and ⏰ on a late escalation are the only human metrics.
