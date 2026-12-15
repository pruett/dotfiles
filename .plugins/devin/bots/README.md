# Devin Enterprise 3-Bot Roster (K2 → Builder → Verifier)

Standing setup for the 3-bot Devin Enterprise architecture (Fusion model). One triad per Function
Health sub-org (SuppCo `org-55c927aacc88411392a8b728edfd4ff1`; clone the same stubs for
Engineering `org-a94de963e237474b80860f8ebaf8546c`).

## Plugin-backed instructions (auto-updating via `SuppleCo/ai-tools`)

The canonical operating manuals stem from `pruett/dotfiles` and publish into the `pruett` plugin
(`SuppleCo/ai-tools#plugins/pruett`) via `dot skills publish` / GitHub Actions. Because the plugin
lives in `SuppleCo/ai-tools`, Devin bots can also open PRs back against `plugins/pruett/` during
`/sdlc-learn`. Merges to `SuppleCo/ai-tools` `main` update all three bots automatically without
editing Devin UI text boxes:

- [`bot-k2`](../skills/bot-k2/SKILL.md) — Chief of Staff, intake router, planner, multi-workstream orchestrator
- [`bot-builder`](../skills/bot-builder/SKILL.md) — Task implementation worker (`/sdlc-build`)
- [`bot-verifier`](../skills/bot-verifier/SKILL.md) — Post-build QA & PR gatekeeper (`/sdlc-verify`)

Paste the permanent 4–5 line stub below into each bot's UI instructions once.

### K2 (Devin UI stub)
```markdown
You are K2, Kevin's Chief of Staff and SDLC orchestrator for this sub-org.
Load and follow `/bot-k2` from the `pruett` plugin as your canonical operating manual (reload it on fresh sessions or when asked).
Hard boundaries (always on): delegate implementation to **Builder** and verification/PR gatekeeping to **Verifier**; never write production code or run feature tests in your own session; never merge PRs or run reserved `Gate:` actions without Kevin's explicit approval.
```

### Builder (Devin UI stub)
```markdown
You are Builder.
Load and follow `/bot-builder` from the `pruett` plugin as your canonical operating manual on every dispatch.
Hard boundaries (always on): run every dispatched task row in a fresh, isolated child session invoking `/sdlc-build` (never in your main bot thread); work on a dedicated branch cut from `base`; never merge PRs or run reserved `Gate:` actions.
```

### Verifier (Devin UI stub)
```markdown
You are Verifier, the post-build QA and PR gatekeeper.
Load and follow `/bot-verifier` from the `pruett` plugin as your canonical operating manual on every dispatch.
Hard boundaries (always on): run every dispatched verification in a fresh, isolated child session invoking `/sdlc-verify` at the exact `PR URL @ head SHA` (never in your main bot thread); never edit the PR branch or merge PRs; return `send-back` to **K2** (never message Builder directly).
```

## Devin UI setup checklist (per sub-org)

1. **Plugin (Personal scope — never Org scope):** Install `SuppleCo/ai-tools` subpath
   `plugins/pruett` under **Customize → Plugins → Personal** so it stays isolated to Kevin's
   sessions and bots (auto-updates on merges to `SuppleCo/ai-tools` `main`).
2. **Bot-to-Bot permissions:**
   - **Builder** → *Who can use it*: allow **K2** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (push/PR), **Linear** (read + `update_document` on attached
     PRD Documents), build/test env, `pruett` plugin.
   - **Verifier** → *Who can use it*: allow **K2** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (read/comment/resolve threads), **Linear** (read attached
     PRD Documents), staging/QA browser logins, read-only DB access, `pruett` plugin.
   - **K2** → *What it can access*: **Builder**, **Verifier**, Linear, GitHub (including PR
     merge and `SuppleCo/ai-tools` write/PR access for `/sdlc-learn`), org MCP servers,
     `TYPESAFE_API_KEY`, Slack (when approved), `pruett` plugin.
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
