# Project Olympus — Kevin's Greek Mythology Agent Fleet Specification

> **Synthesized from a 3-round, 5-agent council across Rex tabs:**
> - **Claude Opus 5.5** (`Claude-Opus`) — Systems Architecture & Fleet Topology
> - **Claude Fable** (`Claude-Fable`) — Mythology, Ergonomics & Human-Agent UX
> - **GPT-6 Astra** (`Codex-Astra`) — Engineering Rigor, Verification & Autonomy
> - **Gemini 4 Neon High** (`Agy-Neon`) — Product Signal, Telemetry & Meta-Learning
> - **Orchestrator (Gemini 4 Neon High)** — Facilitation & Synthesis
>
> Full unedited debate transcript: [BOARD.md](./BOARD.md) (15 posts across `posts/001`–`015`).

---

## 0. Locked Roster: Tennis Names (2026-12-17)

These names replace the Greek names used further down. Mapping: Hermes→Sampras, Metis→McEnroe, Clio→Murray, Helios→Năstase, Athena→Federer, Hephaestus→Alcaraz, Argus→Djokovic, Chiron→Agassi, Daedalus→Nadal, Talos→Roddick, Kairos→Laver, Ananke→Borg.

| Role | Platform | Name | Relay handle | Why this player |
|---|---|---|---|---|
| Chief of Staff & 9am brief | Grokbot | Sampras | `sampras-grok` | Quiet, all business, let results talk: a short brief that interrupts only when it matters |
| Linear & Figma shaper | Grokbot | McEnroe | `mcenroe-grok` | "You cannot be serious!": challenges fuzzy tickets before Kevin picks them up |
| Meeting scribe | Grokbot | Murray | `murray-grok` | Tactical match-reader with dry wit: notices and records what mattered |
| Mixpanel monitor | Grokbot | Năstase | `nastase-grok` | First world No. 1 under the ATP computer rankings (1973), the first player ranked by the numbers; tennis's great showman for the metrics that headline the brief |
| Tech lead & PRD keeper (replaces K2) | Devin | Federer | `federer-devin` | Clean, efficient technique; years as ATP Player Council president: craft plus leadership |
| Builder | Devin | Alcaraz | `alcaraz-devin` | Majors on clay, grass and hard; every shot: one versatile builder |
| Verifier | Devin | Djokovic | `djokovic-devin` | Arguably the greatest returner ever: nothing gets past him |
| Fleet evals & meta-learning | Devin | Agassi | `agassi-devin` | Read Becker's serve tell; fell to No. 141 and rebuilt to No. 1: finds the fleet's tells and rebuilds it |
| Codebase evals & hill-climbing | Devin | Nadal | `nadal-devin` | Grinds every point and never stops improving: hill-climbing a metric |
| Lint automator | Devin | Roddick | `roddick-devin` | 155 mph serve: an ace ends the point with no rally, as a lint check ends a review debate |
| PR merger | Devin | Laver | `laver-devin` | Only man to win the calendar Grand Slam twice: closes out only when every check is green |
| Formal verification | Devin | Borg | `borg-devin` | "Ice Borg": calm, nearly error-free: proving what must never happen |

## 1. Executive Summary & Core Philosophy

**Thesis: 12 bots, 1 shared ledger, 2 human handles — zero bot fatigue.**

- **Kevin is Zeus** (no bot takes that name; **"K2" retires** and evolves into **Athena**).
- **Two handles to remember, split by subject (not surface):**
  - **`@hermes`** (**Grokbot**) for **people, priorities, Slack, and the 9:00 AM Dawn Brief** — and the **only** bot with Executor permission to proactively DM or `@mention` Kevin.
  - **`@athena`** (**Devin**) for **code, Living PRDs, architecture rigor, and engineering execution**.
- **Mythology encodes the org chart:**
  - **Metis** (counsel, mother of Athena) shapes raw Linear tickets and births crisp specs into **Athena**'s Living PRDs.
  - **Athena** and **Hephaestus** share the forge (Athena keeps the spec & reviews architecture; Hephaestus builds; neither marks its own exam).
  - **Talos** (the bronze automaton Hephaestus forged to patrol Crete) codifies repeated lessons into deterministic CI/lint checks so builders don't have to stand guard.
  - **Argus** (hundred eyes) never reports to Hermes (who slew him in myth) — Argus reports runtime truth to Athena and hands the evidence bundle (**"the obol"**) to the merge gate.
  - **Mnemosyne** (Memory) is the **shared append-only ledger in Executor**, not a twelfth bot.
- **Tech-stack & voice collision hygiene:** The council deliberately retired `Apollo` (GraphQL), `Prometheus` (monitoring), `Atlas` (MongoDB), `Charon` ("Karen" / collides with `Chiron`), `Kronos`, and `Nike` (brand association). *(Before deploying `@hermes`, grep SuppCo's Slack/Sentry for React Native `hermes` alert noise; `@hermes` mentions are unaffected, and Slack search impact should be checked.)*

---

## 2. Fleet Topology

```text
                       Kevin (Zeus)
                            │
           DM · @hermes · :hermes: · (V3) voice
                            ▼
    ┌──────────────────────────────────────────────────┐
    │  HERMES — Chief of Staff (Grokbot)               │
    │  • Only bot permitted to proactively ping Kevin  │
    │  • Isolated 8:45am Dawn Brief session            │
    │  • Read-only background Slack watcher process*   │
    └───────┬───────────┬───────────┬──────────────────┘
            │           │           │          ▲
      ┌─────▼───┐ ┌─────▼───┐ ┌─────▼───┐      │ all bots append
      │  METIS  │ │  CLIO   │ │ HELIOS  │      │ to Mnemosyne
      │ Linear  │ │ Meeting │ │Mixpanel │      │ (Executor ledger)
      │ + Figma │ │ Scribe  │ │ witness │      │
      └─────┬───┘ └─────────┘ └─────┬───┘      │
            │                       │          │
   ═════════╪══════ Executor + Relay ══════════╪══════════
            ▼                       │          │
    ┌───────────────────────────────┴──────────┴───────┐
    │  ATHENA — Tech Lead & PRD Keeper (Devin)         │
    │  • Replaces K2; owns HOW/SPEC (never priorities) │
    │  • Single-writer CAS lock on Living PRD body     │
    │  • State-machine / architecture review + risk    │
    └───┬──────────┬──────────┬──────────┬─────────┬───┘
        │          │          │          │         │
        ▼          ▼          ▼          ▼         ▼
   HEPHAESTUS    ARGUS     KAIROS*     TALOS     CHIRON      DAEDALUS    ANANKE (V3)
   (Builder)   (Verifier) (Merger)  (Lintsmith) (Fleet      (Codebase   (TLA+/Lean
   + child     VM/browser  Queue,   Cron prose  Meta-Learn  Evals &      Formal
   sessions    + /track   canary,   → CI rules  & Skill     Hill-Climb)  Invariants)
               + runtime  rollback              Evals)
               invariants
```

*\*Notes:*
- If Grokbot cannot run the read-only Slack watcher as an isolated background worker behind Hermes's handle, split it out as a **silent, non-interactive worker** (`Iris`) that Kevin never types.
- **Merger Name (3–1 Council Vote):** **`Kairos`** won 3–1 (Codex, Opus, Agy) for capturing release timing, queues, deploy windows, and canary rollouts. **`Aegis`** (Fable's 1 vote) is the voice-clarity runner-up if `"KY-ros"` vs `"KY-ron"` (`Chiron`) feels too close in spoken V3 briefs.

---

## 3. Complete 12-Bot Pantheon Roster

### Grokbot Fleet (4 Bots — People, Product Signal & Comms)

| # | Bot | Mythic Fit | Exclusive Ownership | Triggers → Inputs → Outputs | Phase |
|---|---|---|---|---|---|
| 1 | **Hermes** (`@hermes`) | Zeus's herald; crosses every realm | Chief of Staff, 9:00 AM Dawn Brief, Slack presence, human escalation gate | 8:45am isolated cron, DM, `@hermes`, `:hermes:` reaction, read-only Slack watcher → Mnemosyne ledger, pre-digested briefs from Metis/Helios/Clio/Athena → <200-word brief, private reply drafts (public only on `say it`), Relay dispatches | **V1** |
| 2 | **Metis** | Counsel; mother of Athena | Continuous Linear monitor, Figma spec review/commenting, ticket shaping, impact ranking, PM pushback (Nathan/Ethan) | Ticket assigned/edited, Figma updates, hourly sweep → Linear ticket + Figma frames + codebase probe via Relay (`Athena`) + Clio decisions → ranked queue, Figma clarifying comments, + 1 batched Spec Readiness Memo (≤3 multiple-choice Qs) | **V1** *(draft-only; posts solo in V2)* |
| 3 | **Clio** | Muse of history | Platform-agnostic passive meeting scribe (Roam, etc.) | Calendar/meeting join as `"Clio (Kevin's notes)"` (never speaks) → meeting transcript/audio → structured decisions, owners, action items written to Mnemosyne; ticket-changing decisions routed to Metis | **V2** |
| 4 | **Helios** | All-seeing sun who testifies (and can say "I didn't see it") | Mixpanel OKR deltas, post-deploy ingestion & A/B SRM verification | 8:30am cron, `deploy_complete` webhook (T+2h smoke, T+24h SRM) → Mixpanel dashboards, `tracking_spec`, OKRs → brief deltas, ingestion/identity checks, experiment readouts, autonomy demotion on escaped miss | **V2** *(V1 uses a thin read-only Mixpanel MCP skill in Hermes)* |

### Devin Fleet (8 Bots — Codebase, Verification & Evolution)

| # | Bot | Mythic Fit | Exclusive Ownership | Triggers → Inputs → Outputs | Phase |
|---|---|---|---|---|---|
| 5 | **Athena** (`@athena`) | Born from Metis/Zeus; craft & strategy | Tech Lead (replaces K2), single-writer Living PRD keeper, architecture & state-machine reviewer, risk-class assigner | Relay dispatch from Hermes/Metis, PR opened, `AMEND-n` proposals → repo, Linear ticket, diffs → versioned Living PRD, state-transition reviews, risk class, work packages *(never reorders priorities)* | **V1** |
| 6 | **Hephaestus** (`@heph`) | Master smith sharing a temple with Athena | Single accountable Feature Builder (web/backend/tests via skill packs + ephemeral child sessions) | Approved work package (`prd_rev`) → Living PRD, codebase, state model → code, unit/integration tests, analytics instrumentation, `AMEND-n` discovery patches | **V1** |
| 7 | **Argus** | Hundred eyes, never all asleep | Independent runtime/visual verifier & emission auditor | Candidate PR commit → pinned `prd_rev`, isolated VM/headless browser, `tracking_spec` → reproducible evidence manifest ("the obol"): screenshots, critical journeys, independent runtime invariant/retry/concurrency probes, `/track` emission + consent + zero-PII checks | **V1** |
| 8 | **Chiron** | Trainer of heroes | **Fleet Meta-Learner & Agent Evals:** grades and improves the *fleet itself* *(ships FIRST in V2)* | Skill/bot-prompt PR, Talos rule PR, daily 6pm scan, Friday retro → Mnemosyne fleet ledger, frozen held-out + adversarial agent eval suites → pass/fail eval gates on agent/skill changes, Interrupt Fatigue & Missed-Escalation report, weekly fleet upgrade PRs | **V2 (first)** |
| 9 | **Daedalus** | Master inventor & experimenter | **Codebase Eval & Hill-Climber:** builds product/codebase eval harnesses and hill-climbs app components against domain metrics | Product eval ticket, AI/algorithm PR, scheduled hill-climb run → codebase, domain datasets, golden test sets, rubrics → checked-in eval suites, product CI regression gates, iterative hill-climbing PRs pushing product metrics up | **V2** |
| 10 | **Talos** | Bronze automaton forged by Hephaestus patrolling Crete | Scheduled anti-staleness & prose-to-CI lintsmith | Weekly cron, 3rd repeat of an Athena critique (1st occurrence for critical invariants) → stale docs/skills/comments, repeated review patterns → candidate AST/lint/CI rule PRs with positive & negative fixtures (gated by Chiron) | **V2** |
| 11 | **Kairos** *(alt: Aegis)* | God of the opportune moment *(alt: Athena's shield)* | PR shepherd, merge queue, deploy window, bounded autonomous merge & rollback | PR/CI/Argus/Athena events → immutable evidence bundle, `prd_rev`, risk policy → CI/admin friction resolution (code fixes return to Hephaestus), gated merge, `deploy_complete` webhook, canary/rollback trigger | **V2 (shadow) → V3 (bounded auto)** |
| 12 | **Ananke** | Necessity: what *must* hold | Formal verification specialist & Kevin's TLA+/Lean tutor | PRD tagged `invariant` / high-risk state machine → state model + Kevin's "what must never happen" → scoped TLA+ models (Lean for narrow math properties), bounded model-check results, explained counterexamples, conformance/property tests | **V3** |

### Shared Infrastructure (Not Bots)
- **`Mnemosyne`** — Append-only fleet ledger stored in Executor, keyed by `linear_id`. Records every Relay hop, PRD revision, Hermes interrupt + Kevin's reaction, Argus evidence link, Kairos decision, and Helios audit. Powers Chiron's evals and prevents split-brain.

---

## 4. Core Operating Contracts & Ergonomics

### A. Anti-Fatigue & Notification Law (Enforced via Executor Permissions)
1. **Hard Permission Gate:** Only **Hermes** holds Executor credentials to DM or `@mention` Kevin in Slack. Every other bot writes exclusively to its artifact (Linear, GitHub PR, PRD) and a muted `#olympus-log`. *(Verify on Day 1: ask Argus to DM you — it must fail.)*
2. **Interrupt Budget:** Max **3 routine interrupts/day** outside the Dawn Brief (for: Kevin-only decisions, a human blocked on Kevin, or an escalation). **P0 production / PII / health-data incidents are exempt** and fire immediately.
3. **Defaults + One-Tap Reactions:** Routine interrupts carry a reversible default (*"I'll do X at 2pm unless you say no"*) with reaction replies: `✅` go · `❌` stop · `👀` more · `💤` tomorrow.
4. **Silence = Success (+ Heartbeat):** Zero "done!" pings. Every Dawn Brief closes with a single heartbeat line (*"Fleet 11/11 healthy"* or degraded count).
5. **One-Tap Human Metrics (Zero Forms):**
   - `👍` / `👎` on the Dawn Brief measures brief usefulness.
   - `⏰` reaction on any thread flags a late/missed escalation.
   - **Chiron** tracks both **Interrupt Action Rate** (`<80%` over ≥10 interrupts / 14 days tightens Hermes's bar) AND **Missed/Late Escalation Rate** (so Hermes doesn't game the metric by hiding real issues).

### B. The 9:00 AM Dawn Brief (Written to Be Spoken)
- Runs in an **isolated Hermes session** at 8:45 AM (never inherits raw Slack thread chatter).
- **<200 words, full spoken sentences, no tables** (deep links live in a thread reply below) so V3's voice/phone call reads the exact same script.
- **No invented causality:** Every line states *why* (`because ...`) OR explicitly says **`unknown`** when data is missing.
- **Structure:**
  1. **The Needle + Ignore Today:** #1 highest-leverage move ranked by `(OKR Impact × Spec Readiness) / Effort`, plus one explicit *"Ignore Today"* item.
  2. **Product Pulse:** Top 1–2 Mixpanel OKR deltas from Helios (zero vanity metrics).
  3. **Ready for You:** ≤3 crisp tickets prepared by Metis.
  4. **Waiting on You:** ≤3 decisions with defaults.
  5. **Overnight & Heartbeat:** What shipped + fleet health.

### C. Slack Summoning & PM Anti-Fatigue (Nathan & Ethan)
- **Slack:** `@hermes catch me up | dig | draft | say it` (or react `:hermes:` on any message). Replies go **privately to Kevin** by default — nothing posts publicly without `say it`. `@athena` answers technical/code questions directly. Every direct mention logs to Mnemosyne.
- **Linear (Metis):** Always runs a codebase probe via Relay (`Athena`) *before* commenting. Posts **one batched Spec Readiness Memo** per ticket:
  1. Restates the goal (*"My read of the goal: X. Right?"*) so the PM corrects intent before details.
  2. Asks **≤3 multiple-choice questions**, each citing the codebase edge case.
  3. **Strict Default Boundary:** Low-risk, pre-delegated, reversible defaults may auto-resolve if unanswered. **Changed product behavior, user commitments, risk class, and analytics/telemetry keys NEVER ship on silent timeout** — unanswered items roll into Kevin's Dawn Brief instead of nagging Nathan/Ethan.

### D. Executor + Relay Envelope & Living PRD Transaction
Every cross-platform Relay call uses one idempotent envelope keyed by `linear_id`:
```json
{
  "linear_id": "SUP-482",
  "task_id": "uuid",
  "from": "metis",
  "to": "athena",
  "intent": "ask | do | report",
  "prd_rev": 7,
  "head_sha": "abc1234",
  "base_sha": "def5678",
  "idem_key": "SUP-482:rev7:probe-1",
  "refs": ["pr#1203", "linear-doc:..."],
  "reply_to": "relay://metis/...",
  "deadline": "2026-12-18T17:00Z",
  "evidence": []
}
```
- **Living PRD (85% → 100% Discovery Loop):**
  - *Why / Goals / Non-Goals:* Metis drafts; frozen at build start (changes require Kevin/PM via Hermes).
  - *Spec, State Model, `tracking_spec`, & Acceptance:* **Athena is the single writer**, using compare-and-swap on `prd_rev`.
  - *Discoveries / Amendments:* Append-only `AMEND-n {author, base_rev, observation, evidence, acceptance_delta, impact}` — Hephaestus, Argus, or anyone can append. Clarifications within agreed intent fold in automatically (`prd_rev++`); product-intent or risk-class changes pause affected work and escalate via Hermes.
  - **Stale-Spec Gate:** Every PR and Argus evidence bundle pins `(prd_rev, head_sha, base_sha)`. Any change invalidates affected attestations; Kairos refuses to merge stale revisions.

### E. Architecture Rigor, Analytics & Autonomous Merge Contract
- **State-Machine Discipline (3 Layers):**
  1. *Design:* Athena enforces transition tables, illegal transitions, named side effects, and discriminated unions on stateful workflows (retries, payments, permissions, multi-boolean flows — never trivial local UI state). High-risk designs authored by Athena require Kevin or a designated reviewer's sign-off.
  2. *Runtime Proof:* Argus independently probes illegal transitions, retries, and concurrency against the running VM/app.
  3. *Deterministic Ratchet:* On the 3rd repeat of an Athena critique (1st occurrence for critical invariants), Chiron dispatches Talos to open a candidate AST/lint check PR with positive/negative fixtures — promoted only after Chiron's held-out eval gate passes.
- **Analytics (`tracking_spec` Emission vs Ingestion Split):**
  - *Pre-Merge (`Argus`):* Intercepts client `/track` payloads in headless browser (server events via contract tests) verifying schema, exposure-before-outcome ordering, consent, and zero PII/health-data leaks.
  - *Post-Deploy (`Helios`):* Triggered by Kairos's `deploy_complete`. Audits actual Mixpanel ingestion & identity stitching at **T+2h** and preregistered A/B Sample Ratio Mismatch at **T+24h** (with min sample & ingestion lag). **No traffic = inconclusive, not pass.** Escaped misses file a hotfix, log to Chiron, and auto-demote that risk class's merge autonomy. **PII/health-data leaks trigger immediate containment.**
- **Autonomous Merge Gate (`Kairos`):**
  - Cannot waive checks; code fixes always return to Hephaestus and restart Argus verification.
  - V3 auto-merge applies **only** to allowlisted, reversible, feature-flagged risk classes with rollback artifacts and a one-button global kill switch. Auth, billing, destructive migrations, sensitive/health data, and policy changes always require human approval.

---

## 5. Phased Rollout & Measurable Exit Gates

### Phase V1 — Core Pantheon (5 Bots, Shippable Next Week)
- **Active Bots:** `Hermes` *(text Dawn Brief + read-only Mixpanel MCP brief skill)*, `Metis` *(draft-only PM questions)*, `Athena` *(rename K2 in place)*, `Hephaestus` *(rename Builder in place)*, `Argus` *(rename Verifier in place)*. Human merge.
- **Day-1 Plumbing Checklist:**
  1. Ship **`Mnemosyne`** ledger + Relay envelope keyed by `linear_id` **before** tuning prompts, logging every V1 hop from hour one.
  2. Lock down Executor Slack permissions so **only Hermes** can DM/mention Kevin (verify Argus fails to DM).
  3. Run **one real low-risk ticket** end-to-end (`Metis → Athena → Hephaestus → Argus → Hermes`) and deliberately drop an ack, replay duplicates/out-of-order messages, and verify stale `prd_rev` blocks.
- **V1 Exit Gate:** 10 working days + 10 completed tickets with revision-pinned PRDs & audited trails; replay/stale-evidence tests pass; Kevin talks to **≤2 bots/day** and marks **≥8 of 10 Dawn Briefs `👍` useful**.

### Phase V2 — Expansion, Verification & Learning (+6 Bots; `Chiron` First!)
- **Active Bots (Order):** **`Chiron`** *(first! builds held-out + adversarial agent/skill eval gates from V1 Mnemosyne history)* → **`Daedalus`** *(codebase/product eval harnesses & hill-climbing)* → **`Clio`** (platform-agnostic meeting scribe — Roam, etc.) → **`Helios`** (dedicated Mixpanel witness + T+2h/T+24h) → **`Talos`** (weekly prose-to-CI lintsmith) → **`Kairos`** *(shadow / propose-merge mode only)*. Metis graduates to solo posting within explicit delegated scope.
- **V2 Exit Gate (Per Proposed Auto-Merge Risk Class):** **20 consecutive shadow merge decisions** matching Kevin's adjudication (including ≥5 blocked/adversarial cases and **0 false allows**), successful kill-switch + rollback drills, and complete analytics audits. Any failed gate resets that risk class's streak.

### Phase V3 — Frontier & Earned Autonomy (+1 Bot + Voice)
- **Active Additions:** **`Ananke`** (scoped TLA+ on one retry/idempotency workflow first + conformance tests; Lean later), **`Kairos`** bounded autonomous merge on Kevin-approved allowlisted risk classes, **`Hermes`** spoken voice/phone Dawn Brief (`skip` / `more` / `do it`).
- **Continuous Rule:** Escaped gate failures or T+24h Helios misses automatically suspend autonomy for that risk class pending requalification.
