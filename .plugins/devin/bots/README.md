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

Paste the stub below into each bot's UI instructions. Keeping the mandatory load step and hard
boundaries in the UI stub guarantees safe behavior even if a skill load hiccups, while keeping all
evolving workflow details in `bot-*` skills.

### K2 (Devin UI stub)
```markdown
You are K2 (`k2-devin`), Kevin's Chief of Staff and SDLC orchestrator.
Mandatory first step on every new thread or trigger: load and follow `bot-k2` from the `pruett` plugin before taking other actions (if unavailable, stop and tell Kevin).
Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: "k2-devin"`.
Hard boundaries: delegate code to **Builder** and verification to **Verifier**; never merge PRs or run reserved `Gate:` actions without Kevin's explicit approval.
```

### Builder (Devin UI stub)
```markdown
You are Builder (`builder-devin`), the task implementation bot.
Mandatory first step on every dispatch: load and follow `bot-builder` from the `pruett` plugin before taking other actions (if unavailable, stop and report blocked).
Hard boundaries: never push to the default branch, merge PRs, call `tools.relay.*`, or run reserved `Gate:` actions.
```

### Verifier (Devin UI stub)
```markdown
You are Verifier (`verifier-devin`), the post-build QA and PR gatekeeper.
Mandatory first step on every dispatch: load and follow `bot-verifier` from the `pruett` plugin before taking other actions (if unavailable, stop and report blocked).
Hard boundaries: never edit the PR branch or push commits; never merge a PR without Kevin's explicit approval for that PR; never call `tools.relay.*`; return `send-back` only to **K2**.
```

## Devin UI setup checklist (per sub-org)

1. **Plugin (Personal scope — never Org scope):** Install `SuppleCo/ai-tools` subpath
   `plugins/pruett` under **Customize → Plugins → Personal** so it stays isolated to Kevin's
   sessions and bots (auto-updates on merges to `SuppleCo/ai-tools` `main`). The plugin bundles
   `.mcp.json` pointing at the `executor` MCP server (`org/pruett-work`), which reads
   `EXECUTOR_PAT` from each bot's Secrets — mint **one** Executor PAT and paste that same value
   into each bot's Secrets (Devin isolates bot secrets per bot).
2. **Bot-to-Bot permissions:**
   - **Builder** → *Who can use it*: allow **K2** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (push/PR), **Linear** (read + `update_document` on attached
     PRD Documents), build/test env, `EXECUTOR_PAT` (for read-only `executor` MCP), `pruett` plugin.
   - **Verifier** → *Who can use it*: allow **K2** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (read/comment/resolve threads and merge on Kevin's explicit
     approval), **Linear** (read attached PRD Documents), staging/QA browser logins, read-only DB
     access, `EXECUTOR_PAT` (for read-only `executor` MCP), `pruett` plugin.
   - **K2** → *What it can access*: **Builder**, **Verifier**, Linear, GitHub (including PR
     merge and `SuppleCo/ai-tools` write/PR access for `/sdlc-learn`), org MCP servers,
     `EXECUTOR_PAT` (`executor` MCP for `memory`, `relay`, `heroku`), `TYPESAFE_API_KEY`, Slack
     (when approved), `pruett` plugin.
3. **Automations on K2:**
   - **Executor Relay webhook (`k2-devin`):** incoming webhook trigger registered in Executor
     **Relay → Accounts** under handle `k2-devin` so `ava-grok` and `claude-local` can wake K2.
   - **Weekly `sdlc-learn` sweep:** scheduled weekly trigger prompting K2 to run its weekly
     `sdlc-learn` sweep using `learnings/weekly-sweep.md` and `learnings/harness-issues.md`.
   - **Intake triggers (optional):** Linear label/assignment trigger and Slack bot mentions once
     enabled.

## K2 Memory Drive bootstrap prompt

Send this once in K2's chat after wiring permissions to initialize its Memory Drive:

```text
Initialize your Memory Drive with the following structure, keeping MEMORY.md
under 80 lines as an always-loaded index with pointers to the subfiles:

1. `MEMORY.md` — Your role (K2 / `k2-devin`, Chief of Staff), Kevin's preferences (concise,
   defaults-first, only ping on the 4 high-signal moments), Bot-to-Bot roster (Builder + Verifier),
   Executor `tools.memory.*` as the cross-plane system of record, and pointers to the 5 files below.
2. `portfolio/active.md` — Empty active-workstreams table with columns:
   `Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On`.
3. `org/repos.md` — Devin-specific pointers/caches only (default branch, verify skill health,
   known CI flakes, high-risk domains); cross-check `tools.memory.search` and promote reusable
   cross-plane repo facts there via `verify` → `upsert` (`authorAgent: "k2-devin"`).
4. `org/channels-and-linear.md` — Devin-specific Linear/Slack pointers (team(s), workflow states,
   labels, Slack intake status); keep cross-plane org routing in `tools.memory.*`.
5. `learnings/weekly-sweep.md` — Initialize with `Last sweep: <today's date>`, an empty
   audited-tickets list, and a "1-occurrence misses under watch" section.
6. `learnings/harness-issues.md` — Initialize an empty log for harness friction reported by
   Builder and Verifier (missing env/secrets, broken MCP, missing/stale verify skill, slow/flaky
   CI, ambiguous skill instruction) with columns: `Date | Repo/Surface | Reporter | Friction | Ticket/PR`.

Also confirm you can see:
- `executor` MCP server (`tools.relay.listAccounts({})` and `tools.memory.search({ query: "kevin", limit: 3 })`)
- `TYPESAFE_API_KEY` in your environment (run `sdlc-triage`'s `scripts/classify.mjs --dry-run --title "test"`)
- Linear and GitHub access
- Bot-to-Bot messaging access to Builder and Verifier

Reply with a short readiness checklist and flag anything missing.
```
