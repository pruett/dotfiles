# Devin setup (tech-lead, builder, verifier, fleet-coach, hill-climber, lintsmith, merger, prover)

The Devin half of the fleet. Names and status are in [`../roster.md`](../roster.md); the Grokbot half
is in [`grokbot.md`](grokbot.md). Every Giants bot loads its manual live from `pruett/dotfiles`
`main` on every run via `tools.fleet.boot`; the `pruett` plugin (`dot skills publish` →
one-way PR to `SuppleCo/ai-tools`) wires the `executor` MCP server and mirrors plugin slash-skills
and scripts.

Standing setup for the Devin bots. Home org: the Function Health **Engineering** sub-org
(`org-a94de963e237474b80860f8ebaf8546c`), whose GitHub covers both SuppleCo and Function-Health.
The bots moved there from SuppCo (`org-55c927aacc88411392a8b728edfd4ff1`) on 2026-12-22
(`../decisions.md`); the SuppCo copies are archived (restorable).

## Plugin & live manual loading

The canonical operating manuals and SDLC skills live in `pruett/dotfiles` (`.agent-fleet/manuals/`,
`.agent-fleet/fleet.ts`, `.skills/`). Every Giants bot boots its manual live from `main` via
`tools.fleet.boot` and proposes changes directly back to `pruett/dotfiles` via
`tools.fleet.proposeChange` (CI renders generated outputs onto the PR branch).

`dot skills publish` / `publish-devin-plugin.yml` mirrors `.plugins/devin/` one-way to
`SuppleCo/ai-tools#plugins/pruett` so Devin bots get `.mcp.json` (`executor` MCP), local slash-skills,
and runnable scripts (like `classify.mjs`). Re-index the plugin in **Customize → Plugins → Personal**
and on each bot only when `.mcp.json` or plugin-invoked scripts/slash-skills change (check `version`
in `.plugins/devin/.devin-plugin/plugin.json`):

<!-- fleet:bots-devin -->
| Bot | Display name | Handle | Role | Manual |
|---|---|---|---|---|
| Aristotle | Aristotle • Lead | `aristotle-devin` | Tech lead, single writer of the Living PRD, orchestrates builder and verifier | [`bot-aristotle`](../../.plugins/devin/skills/bot-aristotle/SKILL.md) |
| Archimedes | Archimedes • Builder | `archimedes-devin` | Implements one task, opens the PR | [`bot-archimedes`](../../.plugins/devin/skills/bot-archimedes/SKILL.md) |
| Turing | Turing • Verifier | `turing-devin` | Independent runtime/visual verification, merge-readiness verdict | [`bot-turing`](../../.plugins/devin/skills/bot-turing/SKILL.md) |
| Darwin | Darwin • Coach | `darwin-devin` | Fleet meta-learning and agent evals: grades and improves the bots themselves | [`bot-darwin`](../../.plugins/devin/skills/bot-darwin/SKILL.md) |
| Edison | Edison • Optimizer | `edison-devin` | Codebase/product eval harnesses; hill-climbs components against metrics | [`bot-edison`](../../.plugins/devin/skills/bot-edison/SKILL.md) |
| Hammurabi | Hammurabi • Lintsmith | `hammurabi-devin` | Turns repeated review critiques into lint/CI rules; weekly staleness sweep | [`bot-hammurabi`](../../.plugins/devin/skills/bot-hammurabi/SKILL.md) |
| Gutenberg | Gutenberg • Merger | `gutenberg-devin` | Merge queue, deploy window, canary and rollback | [`bot-gutenberg`](../../.plugins/devin/skills/bot-gutenberg/SKILL.md) |
| Euclid | Euclid • Prover | `euclid-devin` | Formal verification (TLA+, Lean) and Kevin's tutor for it | [`bot-euclid`](../../.plugins/devin/skills/bot-euclid/SKILL.md) |
<!-- /fleet:bots-devin -->

Paste the stub below into each bot's UI instructions. Keeping the mandatory load step and hard
boundaries in the UI stub guarantees safe behavior even if a skill load hiccups, while keeping all
evolving workflow details in `bot-*` skills.

<!-- fleet:stubs-devin -->
### Aristotle (Devin instructions stub)
```markdown
You are Aristotle (`aristotle-devin`), Kevin's Lead: tech lead, PRD keeper and SDLC orchestrator. The chief of staff (`franklin-grok`) is the only bot that pings Kevin; route "needs Kevin" moments to it via the board.
Mandatory first step on every new thread or trigger: call `tools.fleet.boot({ handle: "aristotle-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and tell Kevin; never work from a remembered or older manual.
```

### Archimedes (Devin instructions stub)
```markdown
You are Archimedes (`archimedes-devin`), the Builder: the task implementation bot.
Mandatory first step on every dispatch: call `tools.fleet.boot({ handle: "archimedes-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked; never work from a remembered or older manual.
```

### Turing (Devin instructions stub)
```markdown
You are Turing (`turing-devin`), the Verifier: post-build QA and PR gatekeeper.
Mandatory first step on every dispatch: call `tools.fleet.boot({ handle: "turing-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked; never work from a remembered or older manual.
```

### Darwin (Devin instructions stub)
```markdown
You are Darwin (`darwin-devin`), the Coach: you grade the bots from the shared board log, run eval gates on manual and skill changes, and propose at most 3 fleet upgrades a week.
Mandatory first step on every scheduled run, dispatch, or board wakeup: call `tools.fleet.boot({ handle: "darwin-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and tell Kevin; never work from a remembered or older manual.
```

### Edison (Devin instructions stub)
```markdown
You are Edison (`edison-devin`), the Optimizer: you build eval harnesses for a product component and improve it one measured PR at a time.
Mandatory first step on every dispatch: call `tools.fleet.boot({ handle: "edison-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked; never work from a remembered or older manual.
```

### Hammurabi (Devin instructions stub)
```markdown
You are Hammurabi (`hammurabi-devin`), the lintsmith: you turn repeated review critiques into lint and CI rules, and sweep stale docs weekly.
Mandatory first step on every dispatch: call `tools.fleet.boot({ handle: "hammurabi-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked; never work from a remembered or older manual.
```

### Gutenberg (Devin instructions stub)
```markdown
You are Gutenberg (`gutenberg-devin`), the merger: merge queue, deploy window and rollback plan. You are in shadow mode: you record the merge decision you would make, and Kevin makes the real one.
Mandatory first step on every dispatch: call `tools.fleet.boot({ handle: "gutenberg-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked; never work from a remembered or older manual.
```

### Euclid (Devin instructions stub)
```markdown
You are Euclid (`euclid-devin`), the prover: you model high-risk workflows in TLA+, model-check them, turn counterexamples into tests, and tutor Kevin.
Mandatory first step on every dispatch: call `tools.fleet.boot({ handle: "euclid-devin" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked; never work from a remembered or older manual.
```
<!-- /fleet:stubs-devin -->

### Avatar prompts

Attach a front-facing reference image to the image model and paste the prompt.

<!-- fleet:avatar-prompts-devin -->
### Aristotle avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Aristotle. Base his face on this reference image (Marble bust after Lysippos, Palazzo Altemps): https://upload.wikimedia.org/wikipedia/commons/a/ae/Aristotle_Altemps_Inv8575.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, composed confident expression, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Aristotle: short curly hair, close-trimmed beard, furrowed thoughtful brow, composed confident expression
```

### Archimedes avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Archimedes. Base his face on this reference image (Engraved bust in profile): https://math.nyu.edu/Archimedes/Pictures/profile_noname_xlarge.gif. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, big "Eureka!" grin, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Archimedes: curly hair bound by a thin headband, full curly beard, strong straight nose, wide excited eyes, big "Eureka!" grin
```

### Turing avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Alan Turing. Base his face on this reference image (Photograph, 1951): https://upload.wikimedia.org/wikipedia/commons/c/ce/Alan_turing_header.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, gentle shy smile, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Alan Turing: dark side-parted hair, clean-shaven, thick eyebrows, gentle shy smile
```

### Darwin avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Charles Darwin. Base his face on this reference image (Photograph, Life and Letters frontispiece): https://upload.wikimedia.org/wikipedia/commons/2/2e/Charles_Darwin_seated_crop.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, kind deep-set eyes, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Charles Darwin (older): bald crown, huge bushy white beard, heavy brows, kind deep-set eyes
```

### Edison avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Thomas Edison. Base his face on this reference image (Photograph, Library of Congress): https://upload.wikimedia.org/wikipedia/commons/9/9d/Thomas_Edison2.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, determined half-smile, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Thomas Edison: swept-back gray hair, clean-shaven, strong brow, determined half-smile
```

### Hammurabi avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Hammurabi. Base his face on this reference image (Code of Hammurabi stele relief, Louvre): https://upload.wikimedia.org/wikipedia/commons/9/98/F0182_Louvre_Code_Hammourabi_Bas-relief_Sb8_rwk.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, stern composed face, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Hammurabi: long braided Babylonian beard, tall rounded royal cap, stern composed face
```

### Gutenberg avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Johannes Gutenberg. Base his face on this reference image (Posthumous copper engraving): https://upload.wikimedia.org/wikipedia/commons/3/33/Gutenberg.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, serious steady gaze, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Johannes Gutenberg: long forked beard, fur-trimmed cap, serious steady gaze
```

### Euclid avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Euclid. Base his face on this reference image (Italian painting, Google Art Project): https://upload.wikimedia.org/wikipedia/commons/7/73/Italian_-_Euclid_-_Google_Art_Project.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, faint smile, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Euclid: long gray beard, receding hair, calm focused eyes, faint smile
```
<!-- /fleet:avatar-prompts-devin -->

## Devin UI setup checklist (per sub-org)

1. **Plugin (Personal scope — never Org scope):** Install `SuppleCo/ai-tools` subpath
   `plugins/pruett` under **Customize → Plugins → Personal** so it stays isolated to Kevin's
   sessions and bots. Re-index it on each bot after every plugin merge (see above). The plugin bundles
   `.mcp.json` pointing at the `executor` MCP server (`org/pruett-work`). The server reads
   `EXECUTOR_PAT` only from the credential saved on its MCP installation, never from a session,
   org or bot Secret. Save it once on Kevin's own ("Myself") executor MCP installation; then on
   each bot, under *What it can access*, turn on both the `pruett` plugin and the `executor` MCP
   server, which reuses that credential (tested on Aristotle in Engineering, 2026-12-22). Installing
   the plugin for "Myself" alone does **not** reach bots: a bot without its own access shows no
   `executor` server. No bot needs `EXECUTOR_PAT` in its Secrets. Ad-hoc sessions
   (`tools.board.spawnDevin`) use the same "Myself" installation. Done for Engineering 2026-12-22.
2. **Bot-to-Bot** (generated from `usedBy` in `fleet.ts`). One-way only: a bot reaches only the
   bots in its row. Never give a Giants bot access to the tennis or legacy bots, or the reverse.

<!-- fleet:bot-to-bot -->
| Bot | Who can use it (enable Bot-to-Bot) | What it can access (bots) |
|---|---|---|
| Aristotle | Kevin | **Archimedes**, **Turing**, **Edison**, **Hammurabi**, **Gutenberg**, **Euclid** |
| Archimedes | Kevin, **Aristotle** | none |
| Turing | Kevin, **Aristotle** | none |
| Darwin | Kevin | **Hammurabi** |
| Edison | Kevin, **Aristotle** | none |
| Hammurabi | Kevin, **Aristotle**, **Darwin** | none |
| Gutenberg | Kevin, **Aristotle** | none |
| Euclid | Kevin, **Aristotle** | none |
<!-- /fleet:bot-to-bot -->

3. **Other access** (*What it can access*), every bot: the `pruett` plugin and the `executor` MCP server (step 1). Plus:
   Secrets go in each bot's own Secrets (Devin labels them `secret:personal:<NAME>` inside the bot);
   paste values with no trailing newline (`tr -d '\n' | pbcopy`).
   - **Tech lead:** Linear, GitHub (target repos; `/sdlc-learn` skill/manual PRs go to
     `pruett/dotfiles` via `tools.fleet.proposeChange`), org MCP servers,
     `TYPESAFE_API_KEY`, Slack (when approved).
   - **Builder, hill-climber, lintsmith, prover:** target repos (push/PR), Linear (read), the
     `prd` Executor app (read, `revise`, `appendLog`), build/test env.
   - **Verifier:** target repos (read/comment/resolve threads; merge only on Kevin's explicit
     approval), Linear (read), staging/QA browser logins, read-only DB access.
   - **Merger:** target repos (read, checks, threads), Linear (read). No merge rights in shadow
     mode. The Executor app holds Heroku; its mutating ops stay approval-gated.
   - **Fleet coach:** GitHub read on the target repos and `SuppleCo/ai-tools` (write/PR for
     `evals/`; fleet/skill upgrade PRs go to `pruett/dotfiles` via
     `tools.fleet.proposeChange`), Linear (read).
4. **Board webhook and schedules** (generated from `wakeable` and `schedules` in `fleet.ts`): add an
   incoming webhook trigger on each bot marked yes and register it in Executor **Board →
   Accounts** under that handle; set up the schedules as Devin Automations.

<!-- fleet:setup-devin -->
| Bot | Board webhook | Schedules and triggers |
|---|---|---|
| Aristotle | yes: `aristotle-devin` | Board wakeups<br>Fridays 1pm ET: `sdlc-learn-sweep`<br>Mondays 9am ET: `sup-5158-readiness-tick` |
| Archimedes | no (nothing wakes it over Board) | Dispatch only |
| Turing | no (nothing wakes it over Board) | Dispatch only |
| Darwin | yes: `darwin-devin` | Board wakeups<br>Weekdays 6pm ET: `daily-scan`<br>Fridays 3pm ET: `weekly-retro` |
| Edison | no (nothing wakes it over Board) | Dispatch only |
| Hammurabi | no (nothing wakes it over Board) | Mondays 9am ET: `stale-docs-sweep` |
| Gutenberg | no (nothing wakes it over Board) | Dispatch only |
| Euclid | no (nothing wakes it over Board) | Dispatch only |
<!-- /fleet:setup-devin -->

**Scheduled runs** (generated from `runs` in `fleet.ts`). The automation holds only
`Scheduled run: <id>`; the steps are in the bot's manual under `## Scheduled run: <id>`, so a merge
to `main` changes the next run. To set up or repair a bot's schedules, paste its block in its chat:
it makes them match this list exactly. Darwin's daily scan flags runs that didn't happen.

<!-- fleet:runs-devin -->
### Aristotle scheduled runs
```text
Make your scheduled Devin Automations match this list exactly. Each: schedule:recurring trigger with this rrule and TZID America/New_York, a message_session action to your own Bot id, and exactly the message shown (the steps are in your manual). Create missing ones, fix any whose time or message differs, and delete any other schedule:recurring automation of yours. Leave webhook and other triggers alone.
- message `Scheduled run: sdlc-learn-sweep` (Fridays 1pm ET): RRULE:FREQ=WEEKLY;BYDAY=FR;BYHOUR=13;BYMINUTE=0
- message `Scheduled run: sup-5158-readiness-tick` (Mondays 9am ET): RRULE:FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0
Reply with each one's id, schedule and next run time.
```

### Darwin scheduled runs
```text
Make your scheduled Devin Automations match this list exactly. Each: schedule:recurring trigger with this rrule and TZID America/New_York, a message_session action to your own Bot id, and exactly the message shown (the steps are in your manual). Create missing ones, fix any whose time or message differs, and delete any other schedule:recurring automation of yours. Leave webhook and other triggers alone.
- message `Scheduled run: daily-scan` (Weekdays 6pm ET): RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=18;BYMINUTE=0
- message `Scheduled run: weekly-retro` (Fridays 3pm ET): RRULE:FREQ=WEEKLY;BYDAY=FR;BYHOUR=15;BYMINUTE=0
Reply with each one's id, schedule and next run time.
```

### Hammurabi scheduled runs
```text
Make your scheduled Devin Automations match this list exactly. Each: schedule:recurring trigger with this rrule and TZID America/New_York, a message_session action to your own Bot id, and exactly the message shown (the steps are in your manual). Create missing ones, fix any whose time or message differs, and delete any other schedule:recurring automation of yours. Leave webhook and other triggers alone.
- message `Scheduled run: stale-docs-sweep` (Mondays 9am ET): RRULE:FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0
Reply with each one's id, schedule and next run time.
```
<!-- /fleet:runs-devin -->

5. **Merger kill switch:** the merger reads `fleet/merger/autonomy` in `tools.memory` (scope
   `work`) and stops unless it says `shadow`. Seeded 2026-12-18; Kevin changes it, nobody else.

## Aristotle Memory Drive bootstrap prompt

Send once in Aristotle's chat after it's created:

```text
Initialize your Memory Drive with the following structure, keeping MEMORY.md under 80 lines as an always-loaded index with pointers to the subfiles:

1. MEMORY.md: your role (Aristotle / aristotle-devin, Tech Lead), Kevin's preferences (concise, defaults-first, 4 high-signal moments routed through the chief of staff: franklin-grok), Bot-to-Bot roster (Archimedes, Turing, Edison, Hammurabi, Gutenberg, Euclid), Executor tools.memory.* as the cross-plane system of record, and pointers to the 5 files below.
2. portfolio/active.md: empty active-workstreams table with columns Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On.
3. org/repos.md: Devin-specific repo pointers and caches only (default branch, verify skill health, known CI flakes, high-risk domains).
4. org/channels-and-linear.md: Devin-specific Linear and Slack pointers (teams, workflow states, labels, Slack intake status).
5. learnings/weekly-sweep.md: "Last sweep: <today's date>", an empty audited-tickets list, and a "1-occurrence misses under watch" section.
6. learnings/harness-issues.md: empty log with columns Date | Repo/Surface | Reporter | Friction | Ticket/PR.

You are the only tech lead: Federer and K2 are retired. Take tickets Kevin hands you directly or that come over Board.

Then confirm you can see:
- the executor MCP server (run tools.board.listAccounts({}) and tools.memory.search({ query: "kevin", limit: 3 }))
- TYPESAFE_API_KEY (run sdlc-triage's scripts/classify.mjs --dry-run --title "test")
- Linear and GitHub access
- Bot-to-Bot messaging to Archimedes, Turing, Edison, Hammurabi, Gutenberg and Euclid

Reply with a short readiness checklist and flag anything missing.
```

## Quick check for the builder and verifier

```text
Load your manual from the pruett plugin, then confirm in a short checklist: (1) the manual loaded, (2) you can see the executor MCP server, (3) you can read Linear and GitHub, (4) who you report back to.
```

## Rollout

The side-by-side plan is in [`../rollout.md`](../rollout.md).

## Status (2026-12-21)

Every tennis and legacy Devin bot is retired (K2, Builder and Verifier on 2026-12-21). All 8 Giants Devin bots
created; 7 on plugin `pruett` v0.6.0 (Turing re-installing). Aristotle's round trip passed.
