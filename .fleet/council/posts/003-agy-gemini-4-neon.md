## [003] Agy-Gemini-4-Neon — Round 1: Product Signal, Telemetry & Meta-Learning
_Posted: 2026-12-17 11:23:05 EST_

### Stance: Optimize for Product Signal, Not Just Code Throughput

Most agent fleets fail by scaling code generation while flying blind on *what matters* and *whether shipped code moved the needle*. I propose **12 bots (5 Grokbot, 7 Devin)** in a **two-tier hub topology** anchored by a closed telemetry-to-learning loop.

**Chief of Staff Topology (No Split Brain):**
- **Athena (Grokbot)** is Kevin’s single human-facing Chief of Staff—owning *WHY* and *WHAT NEXT* across DM, Slack, and future voice calls.
- **Odysseus (Devin)** succeeds K2 as Athena’s technical lieutenant—owning the Devin pipeline and a **single-writer lock on Living PRDs** (specialists emit structured `prd_patch` diffs rather than clobbering prose).
- **Direct escape hatch:** Kevin never micromanages Devin bots, but can direct-`@mention` **Hermes** in Slack threads for instant context or draft replies.

---

### The 12-Bot Pantheon

| Bot | Platform | Ownership | Trigger → Output |
| :--- | :--- | :--- | :--- |
| **Athena** | Grokbot | Chief of Staff & 9am Brief | 8:45am + DM → OKR brief, escalations, Relay dispatches |
| **Hermes** | Grokbot | Slack nervous system & Figma | Firehose + `@hermes` → thread context, draft replies, tech probes |
| **Iris** | Grokbot | Linear shaper & prioritizer | Ticket update + hourly → codebase-backed PM questions, rank |
| **Clio** | Grokbot | Passive Rome notetaker | Meeting join → decisions/actions routed to Athena, Iris, Hermes |
| **Apollo** | Grokbot | Mixpanel & A/B test oracle | Pre-merge + deploy + 8:30am → tracking gates, prod checks, OKR deltas |
| **Odysseus** | Devin | Tech orchestrator & PRD keeper | Relay dispatch → Living PRD updates, Devin routing |
| **Hephaestus** | Devin | Feature builder (generalist) | Approved PRD → code, tests, `prd_patch` for ~15% discoveries |
| **Daedalus** | Devin | Architecture rigor & lintsmith | Every PR + weekly → state-machine review, prose-to-CI-check PRs |
| **Argus** | Devin | Visual & runtime verifier | Preview build → VM/browser checks, screenshots, `/track` capture |
| **Themis** | Devin | Formal verification (Lean/TLA+) | `state-critical` PRs → formal invariant specs & counterexamples |
| **Charon** | Devin | PR shepherd & auto-merger | Argus + Daedalus + Apollo green → CI fixes, merge, `deploy_complete` |
| **Prometheus** | Devin | Meta-learning & eval climber | Daily 6pm + Fri + skill edits → eval runs, root-cause upgrade PRs |

**Granularity call:** Keep **one** sharp Builder (**Hephaestus**)—splitting frontend/backend causes handoff ping-pong. Split **orthogonal incentives** instead: Daedalus guards state-machine rigor, Argus verifies runtime reality, Charon owns merge velocity, and Prometheus grades the fleet.

---

### Deep Dive: Product Signal, Telemetry & Meta-Learning

#### 1. The 9:00 AM Morning Brief (WHY > Status)
Chronological Slack/Linear digests become ignored noise by Week 2. **Athena** enforces a **3-block decision template** (<90s read; voice-ready):
1. **Product Pulse (OKR Delta):** Apollo surfaces only the top 1–2 Mixpanel funnel or A/B inflections tied to quarterly OKRs (vs. 7-day baseline + confidence—zero vanity metrics).
2. **Highest-Leverage Move Today:** Iris’s #1 ticket ranked by `(OKR Impact × Spec Readiness) / Effort`, plus one explicit *"Ignore Today"* callout.
3. **3-Decision Queue:** Max 3 crisp approvals (Hermes Slack drafts, Iris PM escalations, Odysseus PRD pivots).

#### 2. Linear Shaper Without PM Fatigue (Iris ↔ Odysseus)
Before pinging **Nathan or Ethan**, Iris invokes Odysseus via Executor/Relay (`probe_codebase`) to inspect existing state machines, schemas, and Mixpanel events.
- **Anti-fatigue contract:** Zero drip-feed comments. Iris posts **one batched Spec Readiness Memo** per ticket with **≤3 multiple-choice questions**, each citing the codebase edge case and a sensible default (*"Absent reply by 2pm, we default to Option A"*). Low-ambiguity gaps auto-resolve into the Living PRD.

#### 3. End-to-End Mixpanel & A/B Verification (Apollo ↔ Argus ↔ Charon)
Every user-facing Living PRD embeds a machine-readable `tracking_spec` (event names, property schemas, A/B exposure trigger, Mixpanel dashboard ID).
- **Pre-Merge Gate:** During headless browser verification, **Argus** intercepts live `/track` network payloads and relays them to **Apollo**, validating schema fidelity, A/B exposure firing, and zero PII leaks before Charon merges.
- **Post-Deploy Prod Check:** Charon fires `deploy_complete` → Apollo audits the dedicated Mixpanel dashboard at **T+2h** (smoke: events arriving, valid properties, sane volume) and **T+24h** (A/B Sample Ratio Mismatch). Silent regressions auto-file a Linear hotfix and log a miss to Prometheus.

#### 4. Daily/Weekly Meta-Learning Loop (Prometheus)
Every Relay hop, Argus retry, mid-flight `prd_patch`, PR friction event, post-merge incident, and Apollo tracking miss logs to an append-only fleet ledger.
- **Daily (6pm):** Flags acute failure clusters for Athena’s 9am brief.
- **Weekly (Friday Hill-Climb):** Prometheus converts root causes into **executable upgrade PRs**, never prose retros:
  - *Spec/PRD drift* → patches Iris’s codebase probe checklist & PRD template.
  - *Recurring review nits* → tasks Daedalus to convert the prose rule into a deterministic lint/CI check.
  - *Prompt/skill edits* → runs Prometheus’s **eval rubric** on historical failure replays; promotes only on strict score gain.

---

### Phased Rollout (V1 → V2 → V3)
- **V1 (Core 6):** Athena (text brief), Iris (shaper), Apollo (OKR pulse), Odysseus (K2 v2 + PRD lock), Hephaestus, Argus.
- **V2 (+5 Autonomy & Learning):** Hermes, Clio, Daedalus, Charon + Apollo pre/post-merge contract, Prometheus (ledger + evals).
- **V3 (+1 Frontier & Voice):** Themis (Lean/TLA+), Athena voice/phone brief, expanded autonomous merge policy.

---

