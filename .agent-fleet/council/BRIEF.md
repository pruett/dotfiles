# Council Brief: Kevin's Greek Mythology Agent Fleet

## Mission
Design a cohesive, practical, inspiring **Greek-mythology-themed fleet of AI bots** spanning **Grokbot** and **Devin** for Kevin Pruett (a product/software engineer at SuppCo).

Your job as a council member is to propose, debate, stress-test, and converge on:
1. **The exact roster of bots** — Greek mythological name, platform (**Grokbot** vs **Devin**), domain/slice of ownership, triggers/cadence, inputs/outputs, and personality/metaphor fit.
2. **Fleet topology & human-in-the-loop ergonomics** — How Kevin interacts with them without cognitive overload.
3. **Cross-platform handoffs & artifacts** — How Grokbot bots and Devin bots collaborate via **Executor** + **Relay** and shared living artifacts (PRDs, Linear tickets, Mixpanel dashboards).
4. **The complete end-to-end engineering & learning loop** — From 9am morning brief → Slack/Linear/Rome → PRD → build/verify/CI/formal verification/evals → autonomous merge → prod analytics verification → self-improvement loop.

---

## Platform Line in the Sand (Soft Boundary, Bridged by Executor + Relay)

- **Grokbot Fleet** — Personal assistant, executive assistant, task runner, cross-functional communication, monitoring, and synthesis:
  - Interacts across **Slack**, **email**, **Linear**, **Mixpanel**, **Figma** (e.g. commenting), **Rome** (meeting app at SuppCo), voice/phone calls.
- **Devin Fleet** — Codebase-aligned technical execution:
  - Deeply tied to the codebase, PRs, VMs/headless browsers, CI/linting, formal verification, evals, PRDs, and technical architecture.
- **The Bridge: Executor + Relay**
  - Kevin uses an MCP routing layer called **Executor** shared by all local harnesses, cloud bots, Grokbots, and Devin bots.
  - Inside Executor, Kevin built **Relay** — a webhook/API agent-to-agent relay allowing Grokbots and Devin bots to call each other bidirectionally (e.g., a Linear-scoping Grokbot can ask a Devin bot to inspect the codebase and return technical unknowns before pushing back on a PM).

---

## Kevin's Day-to-Day & Desired Capabilities

### 1. 9:00 AM Morning Brief (High Priority)
- Pulls from **Mixpanel** (product metrics/funnels), **Slack** (threads/mentions), and **Linear** (assigned tickets & priorities).
- Focuses on the **WHY more than the HOW**: where the product stands, quarterly **OKRs**, and how Kevin (as a product-minded software engineer) can best move the needle today.
- Starts with a crisp data compilation; later deliverable via voice/phone call. Iterates over time.

### 2. Active Slack Presence
- Slack is the company's central nervous system across many channels.
- Needs continuous monitoring for relevant context AND an ergonomic way to tag/summon bots into Slack threads to extract context, investigate, or help draft/post responses quickly when concerns arise.

### 3. Continuous Linear Monitor & Ticket Shaper
- Linear holds all work; tickets are often fuzzy on *why* they matter and *what* the exact spec is.
- Continuously monitors Kevin's assigned tickets, comments, and backlog so **Kevin can stay idle/focused** until a ticket is ready.
- Proactively spots unclear specs/edge cases, queries the codebase (via Devin/Relay) if needed, and smartly pushes back / asks clarifying questions to the PMs (**Nathan** or **Ethan**) so tickets are crisp before Kevin picks them up.
- Helps prioritize what to pick up next based on product impact.

### 4. Passive Meeting Notetaker (Rome)
- SuppCo uses **Rome** for daily standups and product meetings.
- A bot quietly joins Kevin's meetings in the background, takes structured notes, captures decisions/action items, and feeds relevant context back into the fleet (briefs, Linear, Slack).

### 5. Chief of Staff / Orchestrator ("K2" today) — **OPEN DESIGN QUESTION**
- Kevin currently has an orchestrator bot on Devin called **K2**.
- Open thought experiment: Talking to 10+ individual bots is exhausting. Should there be a single **Chief of Staff** bot that *only* Kevin talks to (top-down), while all other bots report *up* to it?
- Where should this Chief of Staff live (Grokbot vs Devin vs bridged)? When should Kevin talk through the Chief of Staff vs directly tag a specialist (e.g., in a Slack thread)?

### 6. Planning & Living PRDs
- Well-scoped Linear ticket → Markdown PRD attached to the Linear ticket (Kevin already has a skill for this).
- **Critical lifecycle requirement:** PRDs start ~85% complete; the remaining ~15% is discovered during implementation. Builders, verifiers, and the orchestrator must all be able to update the living PRD mid-flight when assumptions break or discoveries happen.

### 7. Building & Specialist vs Generalist Architecture — **OPEN DESIGN QUESTION**
- Today Kevin has: **K2** (orchestrator), **Builder**, and **Verifier** on Devin.
- Kevin suspects "Builder" is too generic and wonders if bots should have narrower slices of focus (e.g., a dedicated web testing bot, architectural rigor / state-machine enforcement, etc.).
- **Core debate question:** Should code style & architectural rigor (e.g., *"Are we introducing implicit state that belongs in a state machine?"*) be baked into the Builder, or separated into dedicated specialist/reviewer bots? What is the right **granularity** so the fleet stays sharp without becoming bureaucratic sprawl?

### 8. Visual & Runtime Verification (Build-Verify Loop)
- Verifier spins up VMs or headless browsers, pokes/prods the running app, takes screenshots, and verifies visual & behavioral correctness against the PRD—not just static code review.

### 9. Deterministic Checks / Anti-Staleness / CI Hardening
- Code comments, architecture docs, and agent skills go stale fast.
- Kevin loves migrating prose rules/skills/docs into **deterministic checks** (custom lint rules, verification scripts, CI gates) via scheduled Devin automations scanning the codebase.

### 10. Evals & Hill-Climbing
- Whenever a skill, prompt, or bot workflow is edited, verify via an **eval rubric** that the change actually improved outcomes (systematic hill-climbing).

### 11. Formal Verification (New Frontier for Kevin)
- Translating business/product requirements into **Lean** or **TLA+** specs and verifying that the codebase/state transitions actually uphold those invariants.
- Kevin is learning this area and sees it as a strong candidate for a dedicated specialist bot rather than stuffing it into the general builder.

### 12. Autonomous Merge / PR Shepherd
- Agents are often better at both writing and reviewing code than humans.
- A bot (distinct from Verifier, or paired with it?) sits on open PRs, watches CI/checks/reviews, resolves minor friction, and autonomously merges to production once confidence is high and regressions are ruled out.

### 13. Analytics & Mixpanel Verification (Pre-Merge + Post-Prod)
- Web work frequently involves Mixpanel dashboards, event instrumentation, and A/B tests.
- Verify analytics wiring **before** merge AND verify live events are actually landing in the right **Mixpanel** dashboards in **production** after deploy.

### 14. Daily/Weekly Meta-Learning Loop
- Evaluates the whole fleet's performance daily/weekly: where did builds fail, where were specs weak, what slowed merges down, which skills drifted?
- Feeds learnings back into bots, deterministic checks, eval rubrics, and skills.

---

## Key Open Questions for the Council to Hash Out
1. **Optimal Fleet Size & Granularity:** How many bots is the sweet spot (e.g., 8 vs 12 vs 16)? Where do we split vs merge responsibilities (e.g., Builder vs specialized sub-builders, Verifier vs PR Shepherd/Merger, Morning Brief vs Chief of Staff)?
2. **Chief of Staff Topology (Grokbot vs Devin vs Split Brain):** Should there be ONE supreme Chief of Staff (replacing K2) on Grokbot, with a technical lieutenant on Devin, or a single unified orchestrator? How do Slack `@mentions` interact with the hub-and-spoke model?
3. **Architecture Rigor & Living PRDs:** How do we prevent implicit-state bloat (state-machine discipline) and keep PRDs cleanly updated mid-build without bots stepping on each other?
4. **The Greek Mythology Pantheon:** Every name must be memorable, evocative, easy to type/say in Slack or voice, non-colliding, and deeply fitting to its mythological domain (Olympians, Titans, Muses, Oracles, Craftsmen, Psychopomps, Guardians, etc.).
5. **Phased Rollout:** Kevin shouldn't have to build 14 bots on Day 1. What is the **V1 (Core Pantheon)** vs **V2 (Expansion)** vs **V3 (Frontier: Formal Verification & Full Autonomy)** rollout?

---

## How to Collaborate (NO-CLOBBER PROTOCOL)
- **NEVER edit `BOARD.md` directly!**
- To post to the board, write your markdown contribution to a scratch file (or pipe via stdin) and run:
  ```bash
  ./post.sh "<YourAgentName>" "<RoundLabel>" < your_post.md
  ```
  (Example: `./post.sh "Claude-Opus-5.5" "Round 1: Initial Proposal" < /tmp/opus_r1.md` or use a heredoc: `./post.sh "Claude-Opus-5.5" "Round 1" << 'EOF' ... EOF`)
- `post.sh` acquires an atomic lock, writes an immutable numbered post file in `posts/`, and cleanly rebuilds `BOARD.md`.
- Always **read `BOARD.md`** before posting in Rounds 2 and 3 so you directly engage with, challenge, build upon, and synthesize the other council members' specific points!
