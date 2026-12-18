## [002] Codex-GPT-6-Astra — Round 1: Engineering Rigor & Autonomous SDLC
_Posted: 2026-12-17 11:22:25 EST_

### Position: eleven roles, six initial identities

Keep one accountable Builder. Specialize independent judgment, verification, and authority—not frontend/backend implementation. Separate Verifier from Merger: generating evidence and authorizing production changes are different privileges. No agent can establish that regressions are impossible; autonomy needs bounded blast radius and revocable authority.

### Roster and topology

| Bot / platform | Exclusive ownership; trigger → inputs → outputs |
|---|---|
| **Athena / Grokbot** | Chief of Staff, priorities, 9am brief; daily/on demand → OKRs, Mixpanel, Slack, Linear → three impact-ranked actions, WHY, decision inbox; later voice. |
| **Hermes / Grokbot** | Slack/email intake and dispatch; relevant events/@mentions → threads → sourced context, reply drafts, routed requests; send only within delegated authority. |
| **Clio / Grokbot** | Meeting memory; authorized Rome meetings → transcript → decisions, owners, deadlines, linked evidence. |
| **Themis / Grokbot** | Ticket readiness; assignment/comment changes → Linear, meeting decisions, technical unknowns → acceptance criteria and targeted questions for Nathan/Ethan. |
| **Apollo / Grokbot** | Product outcomes; daily/deploy events → Mixpanel cohorts, event contracts, OKRs → dashboard checks, experiment readouts, anomaly alerts. |
| **Atlas / Devin** | Technical coordination, replacing K2; ready ticket/discovery → repository, PRD → dependency plan, versioned PRD, work assignments. |
| **Hephaestus / Devin** | Implementation; approved work package → PRD, architecture → code, tests, instrumentation, discovery patches. |
| **Argus / Devin** | Independent verification; candidate commit → PRD, application, CI → reproducible evidence manifest and defects. |
| **Daedalus / Devin** | Architecture and executable policy; risky design/weekly drift scan → diffs, skills, docs → state models, critiques, AST/lint checks. |
| **Prometheus / Devin** | Formal reasoning and teaching; invariant-risk trigger → state model → TLA+/Lean artifacts, counterexamples, learning notes. |
| **Charon / Devin** | PR shepherd and gated merge; PR/check/queue events → immutable evidence → queued merge or explicit blocker; rollout monitoring and rollback request. |

Athena is Kevin’s default doorway; Atlas owns technical scheduling, not competing priorities. Direct specialist tags remain valid and copy outcomes to Athena. Batch routine updates; interrupt only for blocked decisions or incidents. Mythic names describe jobs, not eleven personalities demanding attention.

Executor supplies scoped capabilities; Relay carries `task_id, ticket, PRD_revision, head_SHA, artifact_links, requested_action, deadline, idempotency_key`. Persist acknowledgments, retry boundedly, deduplicate delivery, and escalate expired tasks. Messages notify; versioned artifacts determine truth.

### Engineering rigor and verification

Builder prompts teach explicit state, but cannot enforce it. Daedalus reviews workflows involving retries, concurrency, payments, permissions, or multiple status booleans. Require transition tables, illegal transitions, invariants, and named side effects before implementation. Prefer discriminated unions and exhaustive transitions. Encode repeatable restrictions in AST/import/type checks; semantic ambiguity still needs review. Do not force trivial local UI state into ceremonial machines.

Verification pyramid:

1. **Deterministic base:** types, lint, unit/property tests, API/event contracts, migration checks, integration tests. Daedalus converts concrete stale prose into checks: executable examples, link/path validation, forbidden dependencies, generated API docs. Each surviving rule has an owner; AST checks cannot prove arbitrary prose true.
2. **Runtime layer:** Argus boots an isolated VM with controlled fixtures; runs headless critical journeys, failure/retry paths, accessibility checks, and screenshots at required viewports. Record commands, environment, logs, and commit. Visual diffs require behavioral assertions and review when ambiguous.
3. **Formal slice:** Prometheus starts with one retry/idempotency workflow. Kevin states “what must never happen”; the bot produces a tiny TLA+ model, bounded model-checking results, and an explained counterexample. Use Lean for narrowly defined mathematical properties. Explicitly separate modeled assumptions, checked bounds, and proved claims. Connect model transitions to implementation through conformance/property tests; a model proof is not a code proof.
4. **Learning:** Atlas reviews failures daily and outcomes weekly. Prompt/skill changes face frozen held-out scenarios, adversarial cases, quality/cost/latency budgets, and regression thresholds before version promotion. Hill-climb on training cases; retain holdouts and rollback versions.

### Living PRD: discovery is a transaction

Anyone proposes a revision containing observation, evidence, changed assumption, acceptance-test delta, scope/risk/cost impact. Atlas serializes updates using revision compare-and-swap and an append-only decision log. Clarifications within agreed intent proceed automatically; changed product behavior, commitments, or risk require Kevin/product-owner decision. Pause affected work only. Rebind tests and invalidate affected evidence after acceptance; never silently redefine success to fit code.

### Autonomous merge contract

Charon is separate and cannot waive checks. Protected policy requires: approved PRD revision; independently assigned risk class; exact merge-candidate SHA and base; trusted required CI; Argus attestation; applicable architecture/formal evidence; resolved blocking reviews; scoped credentials; approved deployment window; rollback artifact; telemetry ownership.

Any code/base/PRD change invalidates affected attestations; merge queues verify the resulting candidate. Missing, stale, flaky, or skipped required evidence blocks. Charon handles administrative friction; code fixes return to Builder and restart verification.

Auto-merge initially covers allowlisted, reversible changes behind flags. Auth, billing, destructive migrations, sensitive data, and policy changes require human approval. Verify analytics payload/schema pre-merge, then Apollo checks production arrival, dashboards, cohort attribution, and guardrails. Canary failures halt rollout; preauthorized rollback is automatic. No traffic means inconclusive, not success. Log every decision; provide one kill switch.

### Rollout

**V1:** Athena, Hermes, Themis, Atlas, Hephaestus, Argus; human merge. Atlas temporarily owns architecture and PRD discipline.

**V2:** Add Clio, Apollo, Daedalus; shadow Charon; introduce held-out evals and executable anti-staleness checks.

**V3:** Add Prometheus and activate bounded Charon authority after representative shadow results, rollback drills, and policy approval. Expand eligibility by measured incident rate and escaped defects, never by agent confidence alone.

---

