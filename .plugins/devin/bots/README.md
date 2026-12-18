# Devin Enterprise V1 Roster (Federer → Alcaraz → Djokovic)

V1 of Kevin's tennis-named fleet (formerly K2 → Builder → Verifier). The Grokbot side (Sampras,
McEnroe) lives in `.plugins/grokbot/`; the full 12-bot roster is in
`~/Projects/olympus-fleet-council/FINAL_FLEET_SPEC.md`.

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
     (when approved), `pruett` plugin.
3. **Automations on Federer:**
   - **Executor Relay webhook (`federer-devin`):** incoming webhook trigger registered in Executor
     **Relay → Accounts** under handle `federer-devin` so `sampras-grok`, `mcenroe-grok` and `claude-local` can wake Federer.
   - **Weekly `sdlc-learn` sweep:** scheduled weekly trigger prompting Federer to run its weekly
     `sdlc-learn` sweep using `learnings/weekly-sweep.md` and `learnings/harness-issues.md`.
   - **Intake triggers (optional):** Linear label/assignment trigger and Slack bot mentions once
     enabled.

## Federer Memory Drive bootstrap prompt

Send this once in Federer's chat after wiring permissions to initialize its Memory Drive:

```text
Initialize your Memory Drive with the following structure, keeping MEMORY.md
under 80 lines as an always-loaded index with pointers to the subfiles:

1. `MEMORY.md` — Your role (Federer / `federer-devin`, Tech Lead), Kevin's preferences (concise,
   defaults-first, 4 high-signal moments routed through Sampras), Bot-to-Bot roster (Alcaraz + Djokovic),
   Executor `tools.memory.*` as the cross-plane system of record, and pointers to the 5 files below.
2. `portfolio/active.md` — Empty active-workstreams table with columns:
   `Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On`.
3. `org/repos.md` — Devin-specific pointers/caches only (default branch, verify skill health,
   known CI flakes, high-risk domains); cross-check `tools.memory.search` and promote reusable
   cross-plane repo facts there via `verify` → `upsert` (`authorAgent: "federer-devin"`).
4. `org/channels-and-linear.md` — Devin-specific Linear/Slack pointers (team(s), workflow states,
   labels, Slack intake status); keep cross-plane org routing in `tools.memory.*`.
5. `learnings/weekly-sweep.md` — Initialize with `Last sweep: <today's date>`, an empty
   audited-tickets list, and a "1-occurrence misses under watch" section.
6. `learnings/harness-issues.md` — Initialize an empty log for harness friction reported by
   Alcaraz and Djokovic (missing env/secrets, broken MCP, missing/stale verify skill, slow/flaky
   CI, ambiguous skill instruction) with columns: `Date | Repo/Surface | Reporter | Friction | Ticket/PR`.

Also confirm you can see:
- `executor` MCP server (`tools.relay.listAccounts({})` and `tools.memory.search({ query: "kevin", limit: 3 })`)
- `TYPESAFE_API_KEY` in your environment (run `sdlc-triage`'s `scripts/classify.mjs --dry-run --title "test"`)
- Linear and GitHub access
- Bot-to-Bot messaging access to Alcaraz and Djokovic

Reply with a short readiness checklist and flag anything missing.
```

## Side-by-side rollout (new bots next to K2 / Builder / Verifier)

The old triad keeps running unchanged while the new one proves itself. Both load the same `pruett`
plugin, which carries both sets of manuals (`bot-k2`, `bot-builder`, `bot-verifier` stay until
retirement), and the shared `sdlc-*` skills accept either tech lead (Federer or K2).

1. **Create the 3 new bots** (Federer, Alcaraz, Djokovic) with the stubs, avatars (`.plugins/fleet/AVATARS.md`), permissions and
   secrets above. Bot-to-Bot: Federer → Alcaraz/Djokovic only; never cross-wire to Builder/Verifier.
2. **Relay:** register `federer-devin` with the *new* Federer's webhook. Leave `k2-devin` as is.
3. **Bootstrap** Federer's Memory Drive with the prompt above. Copy over anything durable from K2's
   Memory Drive (`org/repos.md`, `org/channels-and-linear.md`, `learnings/*`) by hand, not by
   letting both bots write the same files.
4. **Split intake, don't share it:** existing tickets and triggers stay on K2. Give Federer only
   tickets you hand it directly (or a new Linear label such as `fleet:v1`). No ticket goes to both.
   Don't move K2's Linear/Slack/weekly `sdlc-learn` triggers yet.
5. **Shadow period:** run 3–5 low-risk tickets through Federer. Compare against K2 on plan quality,
   PR quality, Djokovic catches, and pings to Kevin.
6. **Cut over triggers** one at a time (Linear label/assignment → weekly `sdlc-learn` → Slack) from K2
   to Federer. Once K2 has no open workstreams, pause K2/Builder/Verifier.
7. **Retire:** remove `k2-devin` from Relay, delete `bot-k2`/`bot-builder`/`bot-verifier` from the
   plugin, and drop the "or K2" wording from `.skills/sdlc-*`.
