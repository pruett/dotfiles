# Devin setup (tech-lead, builder, verifier)

The Devin half of the fleet. Names and status are in [`../roster.md`](../roster.md); the Grokbot half
is in [`grokbot.md`](grokbot.md). Manuals live in `.plugins/devin/skills/bot-<name>/SKILL.md` and
reach the bots through the `pruett` plugin (`dot skills publish` → PR on `SuppleCo/ai-tools`).

Standing setup for the 3-bot Devin Enterprise architecture (Fusion model). One triad per Function
Health sub-org (SuppCo `org-55c927aacc88411392a8b728edfd4ff1`; clone the same stubs for
Engineering `org-a94de963e237474b80860f8ebaf8546c`).

## Plugin-backed instructions (auto-updating via `SuppleCo/ai-tools`)

The canonical operating manuals stem from `pruett/dotfiles` and publish into the `pruett` plugin
(`SuppleCo/ai-tools#plugins/pruett`) via `dot skills publish` / GitHub Actions. Because the plugin
lives in `SuppleCo/ai-tools`, Devin bots can also open PRs back against `plugins/pruett/` during
`/sdlc-learn`. Merges to `SuppleCo/ai-tools` `main` update all three bots automatically without
editing Devin UI text boxes:

- [`bot-federer`](../skills/bot-federer/SKILL.md) — Tech Lead and PRD keeper: intake router, planner, multi-workstream orchestrator
- [`bot-alcaraz`](../skills/bot-alcaraz/SKILL.md) — Task implementation worker (`/sdlc-build`)
- [`bot-djokovic`](../skills/bot-djokovic/SKILL.md) — Post-build QA & PR gatekeeper (`/sdlc-verify`)

Paste the stub below into each bot's UI instructions. Keeping the mandatory load step and hard
boundaries in the UI stub guarantees safe behavior even if a skill load hiccups, while keeping all
evolving workflow details in `bot-*` skills.

### Federer (Devin UI stub)
```markdown
You are Federer (`federer-devin`), Kevin's Tech Lead, PRD keeper and SDLC orchestrator (formerly K2). Sampras (`sampras-grok`) is Kevin's Chief of Staff and the only bot that pings him; route "needs Kevin" moments to Sampras via relay.
Mandatory first step on every new thread or trigger: load and follow `bot-federer` from the `pruett` plugin before taking other actions (if unavailable, stop and tell Kevin).
Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: "federer-devin"`.
Hard boundaries: delegate code to **Alcaraz** and verification to **Djokovic**; never merge PRs or run reserved `Gate:` actions without Kevin's explicit approval.
```

### Alcaraz (Devin UI stub)
```markdown
You are Alcaraz (`alcaraz-devin`), the Builder: the task implementation bot.
Mandatory first step on every dispatch: load and follow `bot-alcaraz` from the `pruett` plugin before taking other actions (if unavailable, stop and report blocked).
Hard boundaries: never push to the default branch, merge PRs, call `tools.relay.*`, or run reserved `Gate:` actions.
```

### Djokovic (Devin UI stub)
```markdown
You are Djokovic (`djokovic-devin`), the Verifier: post-build QA and PR gatekeeper.
Mandatory first step on every dispatch: load and follow `bot-djokovic` from the `pruett` plugin before taking other actions (if unavailable, stop and report blocked).
Hard boundaries: never edit the PR branch or push commits; never merge a PR without Kevin's explicit approval for that PR; never call `tools.relay.*`; return `send-back` only to **Federer**.
```

## Devin UI setup checklist (per sub-org)

1. **Plugin (Personal scope — never Org scope):** Install `SuppleCo/ai-tools` subpath
   `plugins/pruett` under **Customize → Plugins → Personal** so it stays isolated to Kevin's
   sessions and bots (auto-updates on merges to `SuppleCo/ai-tools` `main`). The plugin bundles
   `.mcp.json` pointing at the `executor` MCP server (`org/pruett-work`), which reads
   `EXECUTOR_PAT` from each bot's Secrets — mint **one** Executor PAT and paste that same value
   into each bot's Secrets (Devin isolates bot secrets per bot).
2. **Bot-to-Bot permissions:**
   - **Alcaraz** → *Who can use it*: allow **Federer** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (push/PR), **Linear** (read + `update_document` on attached
     PRD Documents), build/test env, `EXECUTOR_PAT` (for read-only `executor` MCP), `pruett` plugin.
   - **Djokovic** → *Who can use it*: allow **Federer** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (read/comment/resolve threads and merge on Kevin's explicit
     approval), **Linear** (read attached PRD Documents), staging/QA browser logins, read-only DB
     access, `EXECUTOR_PAT` (for read-only `executor` MCP), `pruett` plugin.
   - **Federer** → *What it can access*: **Alcaraz**, **Djokovic**, Linear, GitHub (including PR
     merge and `SuppleCo/ai-tools` write/PR access for `/sdlc-learn`), org MCP servers,
     `EXECUTOR_PAT` (`executor` MCP for `memory`, `relay`, `heroku`), `TYPESAFE_API_KEY`, Slack
     (when approved), `pruett` plugin. `TYPESAFE_API_KEY` is not exported into the shell by default;
     Federer loads it per command when it runs triage, which is fine.
   - **One-way only:** neither Alcaraz nor Djokovic gets access to any other bot. Workers return
     results in the conversation Federer started; Djokovic's send-backs go through Federer, which
     owns the 2-strike rule. Never give Federer access to the legacy Builder or Verifier.
3. **Automations on Federer:**
   - **Executor Relay webhook (`federer-devin`):** incoming webhook trigger registered in Executor
     **Relay → Accounts** under handle `federer-devin` so `sampras-grok`, `mcenroe-grok` and `claude-local` can wake Federer.
   - **Weekly `sdlc-learn` sweep** (not yet: K2 keeps it until cutover, see `../rollout.md`): scheduled weekly trigger prompting Federer to run its weekly
     `sdlc-learn` sweep using `learnings/weekly-sweep.md` and `learnings/harness-issues.md`.
   - **Intake triggers (not yet, same reason):** Linear label/assignment trigger and Slack bot
     mentions once enabled.

## Federer Memory Drive bootstrap prompt

Sent once in Federer's chat on 2026-12-18 (Federer replied: MEMORY.md 28 lines, 5 subfiles, rollout
rule saved):

```text
Initialize your Memory Drive with the following structure, keeping MEMORY.md under 80 lines as an always-loaded index with pointers to the subfiles:

1. MEMORY.md: your role (Federer / federer-devin, Tech Lead), Kevin's preferences (concise, defaults-first, 4 high-signal moments routed through Sampras), Bot-to-Bot roster (Alcaraz + Djokovic), Executor tools.memory.* as the cross-plane system of record, and pointers to the 5 files below.
2. portfolio/active.md: empty active-workstreams table with columns Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On.
3. org/repos.md: Devin-specific repo pointers and caches only (default branch, verify skill health, known CI flakes, high-risk domains).
4. org/channels-and-linear.md: Devin-specific Linear and Slack pointers (teams, workflow states, labels, Slack intake status).
5. learnings/weekly-sweep.md: "Last sweep: <today's date>", an empty audited-tickets list, and a "1-occurrence misses under watch" section.
6. learnings/harness-issues.md: empty log with columns Date | Repo/Surface | Reporter | Friction | Ticket/PR.

Rollout rule: K2 (k2-devin) with Builder and Verifier is still running in parallel. Never touch K2's tickets, PRs or Memory Drive. Only take tickets Kevin hands you directly or that come over relay. Sampras isn't live yet, so message Kevin directly for your 4 "needs Kevin" moments.

Then confirm you can see:
- the executor MCP server (run tools.relay.listAccounts({}) and tools.memory.search({ query: "kevin", limit: 3 }))
- TYPESAFE_API_KEY (run sdlc-triage's scripts/classify.mjs --dry-run --title "test")
- Linear and GitHub access
- Bot-to-Bot messaging to Alcaraz and Djokovic

Reply with a short readiness checklist and flag anything missing.
```

(The `fleet:v1` Linear label was dropped: it doesn't exist, and tickets reach Federer directly or
over Relay. The "Sampras isn't live yet" line is out of date; Federer's manual routes to Sampras
whenever `sampras-grok` is in Relay, which it now is.)

## Quick check for the builder and verifier

```text
Load your manual from the pruett plugin, then confirm in a short checklist: (1) the manual loaded, (2) you can see the executor MCP server, (3) you can read Linear and GitHub, (4) who you report back to.
```

## Rollout

The side-by-side plan with K2 / Builder / Verifier and the K2 → Federer migration message are in
[`../rollout.md`](../rollout.md).

## Status (2026-12-18)

Federer, Alcaraz and Djokovic created next to the legacy triad. Federer: manual, Executor, memory,
Linear, GitHub, TypeSafe and Bot-to-Bot all confirmed; Relay round trip passed. Plugin `pruett`
v0.4.1 on `SuppleCo/ai-tools` (PR #25) carries both old and new manuals.
