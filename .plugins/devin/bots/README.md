# Devin Enterprise 3-Bot Roster (K2 → Builder → Verifier)

Standing instructions and setup checklist for the 3-bot Devin Enterprise architecture (Fusion
model). One triad per Function Health sub-org (currently SuppCo `org-55c927aacc88411392a8b728edfd4ff1`;
clone the same files for Engineering `org-a94de963e237474b80860f8ebaf8546c`).

These files are version-controlled here and pasted into each Devin Bot's instructions in the
Devin Enterprise web app (Devin plugins ship skills, not bot settings).

- [k2.md](k2.md) — Chief of Staff, intake router, planner, multi-workstream orchestrator
- [builder.md](builder.md) — Task implementation worker (`/sdlc-build`)
- [verifier.md](verifier.md) — Post-build QA & PR gatekeeper (`/sdlc-verify`)

## Devin UI setup checklist (per sub-org)

1. **Plugin:** Install `pruett/dotfiles` subpath `.plugins/devin` (auto-updates on pushes to `main`).
2. **Bot-to-Bot permissions:**
   - **Builder** → *Who can use it*: allow **K2** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (push/PR), build/test env, `dotfiles` plugin.
   - **Verifier** → *Who can use it*: allow **K2** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (read/comment/resolve threads), staging/QA browser logins,
     read-only DB access, `dotfiles` plugin.
   - **K2** → *What it can access*: **Builder**, **Verifier**, Linear, GitHub (including PR
     merge), org MCP servers, `TYPESAFE_API_KEY`, Slack (when approved), `dotfiles` plugin.
3. **Automations on K2:**
   - **Weekly `sdlc-learn` sweep:** scheduled weekly trigger prompting K2 to run its weekly
     `sdlc-learn` sweep using `learnings/weekly-sweep.md`.
   - **Intake triggers (optional):** Linear label/assignment trigger and Slack bot mentions once
     enabled.

## K2 Memory Drive bootstrap prompt

Send this once in K2's chat after wiring permissions to initialize its Memory Drive:

```text
Initialize your Memory Drive for this sub-org with the following structure, keeping MEMORY.md
under 80 lines as an always-loaded index with pointers to the subfiles:

1. `MEMORY.md` — Your role (K2 Chief of Staff for this sub-org), Kevin's preferences (concise,
   defaults-first, only ping on the 4 high-signal moments), Bot-to-Bot roster (Builder + Verifier),
   and pointers to the 4 files below.
2. `portfolio/active.md` — Empty active-workstreams table with columns:
   `Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On`.
3. `org/repos.md` — Inspect your connected GitHub repos and MCP servers, and record only
   non-obvious facts: default branch, whether a verify skill exists, known CI checks/flakes, and
   high-risk domains. Do not duplicate READMEs or package.json scripts.
4. `org/channels-and-linear.md` — Inspect your connected Linear workspace and record the relevant
   team(s), workflow states, and labels. Note Slack intake status.
5. `learnings/weekly-sweep.md` — Initialize with `Last sweep: <today's date>`, an empty
   audited-tickets list, and a "1-occurrence misses under watch" section.

Also confirm you can see:
- `TYPESAFE_API_KEY` in your environment (run `sdlc-triage`'s `scripts/classify.mjs --dry-run --title "test"`)
- Linear and GitHub access
- Bot-to-Bot messaging access to Builder and Verifier

Reply with a short readiness checklist and flag anything missing.
```
