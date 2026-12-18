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

<!-- fleet:bots-devin -->
| Bot | Handle | Role | Manual |
|---|---|---|---|
| Aristotle | `aristotle-devin` | Tech lead, single writer of the Living PRD, orchestrates builder and verifier | [`bot-aristotle`](../../.plugins/devin/skills/bot-aristotle/SKILL.md) |
| Archimedes | `archimedes-devin` | Implements one task, opens the PR | [`bot-archimedes`](../../.plugins/devin/skills/bot-archimedes/SKILL.md) |
| Turing | `turing-devin` | Independent runtime/visual verification, merge-readiness verdict | [`bot-turing`](../../.plugins/devin/skills/bot-turing/SKILL.md) |
| Federer (until Aristotle is proven) | `federer-devin` | tech-lead | [`bot-federer`](../../.plugins/devin/skills/bot-federer/SKILL.md) |
| Alcaraz (until Archimedes is proven) | `alcaraz-devin` | builder | [`bot-alcaraz`](../../.plugins/devin/skills/bot-alcaraz/SKILL.md) |
| Djokovic (until Turing is proven) | `djokovic-devin` | verifier | [`bot-djokovic`](../../.plugins/devin/skills/bot-djokovic/SKILL.md) |
<!-- /fleet:bots-devin -->

Paste the stub below into each bot's UI instructions. Keeping the mandatory load step and hard
boundaries in the UI stub guarantees safe behavior even if a skill load hiccups, while keeping all
evolving workflow details in `bot-*` skills.

<!-- fleet:stubs-devin -->
### Aristotle (Devin instructions stub)
```markdown
You are Aristotle (`aristotle-devin`), Kevin's Tech Lead, PRD keeper and SDLC orchestrator. The chief of staff (`franklin-grok`, or `sampras-grok` until Franklin is in `tools.relay.listAccounts`) is the only bot that pings Kevin; route "needs Kevin" moments to it via relay.
Mandatory first step on every new thread or trigger: load and follow `bot-aristotle` from the `pruett` plugin before taking other actions (if unavailable, stop and tell Kevin).
Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: "aristotle-devin"`.
Hard boundaries: delegate code to **Archimedes** and verification to **Turing**; never touch other tech leads' tickets, PRs or Memory Drive; never merge PRs or run reserved `Gate:` actions without Kevin's explicit approval.
```

### Archimedes (Devin instructions stub)
```markdown
You are Archimedes (`archimedes-devin`), the Builder: the task implementation bot.
Mandatory first step on every dispatch: load and follow `bot-archimedes` from the `pruett` plugin before taking other actions (if unavailable, stop and report blocked).
Hard boundaries: never push to the default branch, merge PRs, call `tools.relay.*`, or run reserved `Gate:` actions.
```

### Turing (Devin instructions stub)
```markdown
You are Turing (`turing-devin`), the Verifier: post-build QA and PR gatekeeper.
Mandatory first step on every dispatch: load and follow `bot-turing` from the `pruett` plugin before taking other actions (if unavailable, stop and report blocked).
Hard boundaries: never edit the PR branch or push commits; never merge a PR without Kevin's explicit approval for that PR; never call `tools.relay.*`; return `send-back` only to **Aristotle**.
```
<!-- /fleet:stubs-devin -->

### Avatar prompts

Attach a front-facing reference image to the image model, paste the prompt, then run
`python3 ~/.dotfiles/.agent-fleet/avatars/pixelate.py generated.png <name>.png`. Style and rules:
[`../avatars/AVATARS.md`](../avatars/AVATARS.md).

<!-- fleet:avatar-prompts-devin -->
### Aristotle avatar
```text
Square 1:1 avatar. Retro 16-bit console character portrait of Aristotle, modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, composed confident expression, friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from sky blue at the top to indigo at the bottom. No text, no logos, no props.

Aristotle: short curly hair, close-trimmed beard, furrowed thoughtful brow, composed confident expression
```

### Archimedes avatar
```text
Square 1:1 avatar. Retro 16-bit console character portrait of Archimedes, modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, big "Eureka!" grin, friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from peach at the top to orange at the bottom. No text, no logos, no props.

Archimedes: wild gray hair and beard, wide excited eyes, big "Eureka!" grin
```

### Turing avatar
```text
Square 1:1 avatar. Retro 16-bit console character portrait of Alan Turing, modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, gentle shy smile, friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from ice blue at the top to violet at the bottom. No text, no logos, no props.

Alan Turing: dark side-parted hair, clean-shaven, thick eyebrows, gentle shy smile
```
<!-- /fleet:avatar-prompts-devin -->

## Devin UI setup checklist (per sub-org)

1. **Plugin (Personal scope — never Org scope):** Install `SuppleCo/ai-tools` subpath
   `plugins/pruett` under **Customize → Plugins → Personal** so it stays isolated to Kevin's
   sessions and bots (auto-updates on merges to `SuppleCo/ai-tools` `main`). The plugin bundles
   `.mcp.json` pointing at the `executor` MCP server (`org/pruett-work`), which reads
   `EXECUTOR_PAT` from each bot's Secrets — mint **one** Executor PAT and paste that same value
   into each bot's Secrets (Devin isolates bot secrets per bot).
2. **Bot-to-Bot permissions:**
   - **Archimedes** → *Who can use it*: allow **Aristotle** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (push/PR), **Linear** (read + `update_document` on attached
     PRD Documents), build/test env, `EXECUTOR_PAT` (for read-only `executor` MCP), `pruett` plugin.
   - **Turing** → *Who can use it*: allow **Aristotle** (enable Bot-to-Bot messaging) + Kevin.
     *What it can access*: target repos (read/comment/resolve threads and merge on Kevin's explicit
     approval), **Linear** (read attached PRD Documents), staging/QA browser logins, read-only DB
     access, `EXECUTOR_PAT` (for read-only `executor` MCP), `pruett` plugin.
   - **Aristotle** → *What it can access*: **Archimedes**, **Turing**, Linear, GitHub (including PR
     merge and `SuppleCo/ai-tools` write/PR access for `/sdlc-learn`), org MCP servers,
     `EXECUTOR_PAT` (`executor` MCP for `memory`, `relay`, `heroku`), `TYPESAFE_API_KEY`, Slack
     (when approved), `pruett` plugin. `TYPESAFE_API_KEY` is not exported into the shell by default;
     Aristotle loads it per command when it runs triage, which is fine.
   - **One-way only:** neither Archimedes nor Turing gets access to any other bot. Workers return
     results in the conversation Aristotle started; Turing's send-backs go through Aristotle, which
     owns the 2-strike rule. Never give Aristotle access to Alcaraz, Djokovic, or the legacy
     Builder and Verifier, and never give Federer access to Archimedes or Turing.
3. **Automations on Aristotle:**
   - **Executor Relay webhook (`aristotle-devin`):** incoming webhook trigger registered in Executor
     **Relay → Accounts** under handle `aristotle-devin` so the chief of staff, the shaper and
     `claude-local` can wake Aristotle.
   - **Weekly `sdlc-learn` sweep** (not yet: K2 keeps it until cutover, see `../rollout.md`):
     scheduled weekly trigger prompting Aristotle to run its weekly `sdlc-learn` sweep using
     `learnings/weekly-sweep.md` and `learnings/harness-issues.md`.
   - **Intake triggers (not yet, same reason):** Linear label/assignment trigger and Slack bot
     mentions once enabled.

## Aristotle Memory Drive bootstrap prompt

Send once in Aristotle's chat after it's created (the same prompt Federer got on 2026-12-18, with
Giants names and the current rollout rule):

```text
Initialize your Memory Drive with the following structure, keeping MEMORY.md under 80 lines as an always-loaded index with pointers to the subfiles:

1. MEMORY.md: your role (Aristotle / aristotle-devin, Tech Lead), Kevin's preferences (concise, defaults-first, 4 high-signal moments routed through the chief of staff: franklin-grok, or sampras-grok until Franklin is in tools.relay.listAccounts), Bot-to-Bot roster (Archimedes + Turing), Executor tools.memory.* as the cross-plane system of record, and pointers to the 5 files below.
2. portfolio/active.md: empty active-workstreams table with columns Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On.
3. org/repos.md: Devin-specific repo pointers and caches only (default branch, verify skill health, known CI flakes, high-risk domains).
4. org/channels-and-linear.md: Devin-specific Linear and Slack pointers (teams, workflow states, labels, Slack intake status).
5. learnings/weekly-sweep.md: "Last sweep: <today's date>", an empty audited-tickets list, and a "1-occurrence misses under watch" section.
6. learnings/harness-issues.md: empty log with columns Date | Repo/Surface | Reporter | Friction | Ticket/PR.

Rollout rule: Federer (federer-devin, with Alcaraz and Djokovic) and K2 (k2-devin, with Builder and Verifier) are still running in parallel. Never touch their tickets, PRs or Memory Drives. Only take tickets Kevin hands you directly or that come over relay.

Then confirm you can see:
- the executor MCP server (run tools.relay.listAccounts({}) and tools.memory.search({ query: "kevin", limit: 3 }))
- TYPESAFE_API_KEY (run sdlc-triage's scripts/classify.mjs --dry-run --title "test")
- Linear and GitHub access
- Bot-to-Bot messaging to Archimedes and Turing

Reply with a short readiness checklist and flag anything missing.
```

## Quick check for the builder and verifier

```text
Load your manual from the pruett plugin, then confirm in a short checklist: (1) the manual loaded, (2) you can see the executor MCP server, (3) you can read Linear and GitHub, (4) who you report back to.
```

## Rollout

The side-by-side plan is in [`../rollout.md`](../rollout.md).

## Status (2026-12-18)

Federer, Alcaraz and Djokovic live next to the legacy triad. Federer: manual, Executor, memory,
Linear, GitHub, TypeSafe and Bot-to-Bot all confirmed; Relay round trip passed. Aristotle,
Archimedes and Turing: manuals written (plugin `pruett` v0.5.0), stubs ready, bots not created yet.
