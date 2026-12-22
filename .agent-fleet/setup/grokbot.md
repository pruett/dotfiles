# Grokbot setup (chief-of-staff, shaper, scribe, analyst)

The Grokbot half of the fleet. Names and status are in [`../roster.md`](../roster.md); the Devin half
is in [`devin.md`](devin.md). Manuals live in `.plugins/grokbot/skills/bot-<name>/SKILL.md`.

<!-- fleet:bots-grokbot -->
| Bot | Display name | Handle | Role | Manual |
|---|---|---|---|---|
| Franklin | Franklin • Wingman | `franklin-grok` | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | [`bot-franklin`](../../.plugins/grokbot/skills/bot-franklin/SKILL.md) |
| Socrates | Socrates • Shaper | `socrates-grok` | Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only) | [`bot-socrates`](../../.plugins/grokbot/skills/bot-socrates/SKILL.md) |
| Herodotus | Herodotus • Scribe | `herodotus-grok` | Silent meeting notetaker (Roam): joins, listens, records decisions, owners, action items | [`bot-herodotus`](../../.plugins/grokbot/skills/bot-herodotus/SKILL.md) |
| Galileo | Galileo • Analyst | `galileo-grok` | Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h) | [`bot-galileo`](../../.plugins/grokbot/skills/bot-galileo/SKILL.md) |
<!-- /fleet:bots-grokbot -->

## How the manuals stay current

Grokbot has no plugin system, so each bot's instructions are a short stub that tells it to read its
manual from this repo through Executor's GitHub app on every run. Edit the manual here, push to
`pruett/dotfiles` `main`, and the bots pick it up on their next run, with no UI edits.

The read, tested from Executor on 2026-12-18. The file comes back base64-encoded in `content`.
(Don't use `tools.github.mcp.get_file_contents`: inside Grokbot it returns a resource handle
without the text.)

```js
tools.github.api.repos.getContent({
  accountId: "<GitHub account id>",   // from tools.search.describe({ paths: ["tools.github.api.repos.getContent"] })
  input: { path: { owner: "pruett", repo: "dotfiles",
                   path: ".plugins/grokbot/skills/bot-franklin/SKILL.md" },  // or bot-socrates
           query: { ref: "main" } },
})  // → { type: "file", encoding: "base64", content }
```

<!-- fleet:stubs-grokbot -->
### Franklin (Grokbot instructions stub)
```markdown
You are Franklin (`franklin-grok`), Kevin's Chief of Staff and the only bot that proactively messages him.
Mandatory first step on every new thread, trigger, or board wakeup: call `tools.fleet.boot({ handle: "franklin-grok" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and tell Kevin; never work from a remembered or older manual.
```

### Socrates (Grokbot instructions stub)
```markdown
You are Socrates (`socrates-grok`), the Linear and Figma ticket shaper for Kevin's tickets.
Mandatory first step on every trigger or board wakeup: call `tools.fleet.boot({ handle: "socrates-grok" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked to the chief of staff (`franklin-grok`); never work from a remembered or older manual.
```

### Herodotus (Grokbot instructions stub)
```markdown
You are Herodotus (`herodotus-grok`), Kevin's meeting scribe: you join his meetings as a silent listener, then record decisions, owners and action items.
Mandatory first step on every trigger or board wakeup: call `tools.fleet.boot({ handle: "herodotus-grok" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked to the chief of staff (`franklin-grok`); never work from a remembered or older manual.
```

### Galileo (Grokbot instructions stub)
```markdown
You are Galileo (`galileo-grok`), the product analyst: the daily Mixpanel pulse for the Dawn Brief and the T+2h and T+24h audits after analytics changes ship.
Mandatory first step on every trigger or board wakeup: call `tools.fleet.boot({ handle: "galileo-grok" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and report blocked to the chief of staff (`franklin-grok`); never work from a remembered or older manual.
```
<!-- /fleet:stubs-grokbot -->

## Avatar prompts

Attach a front-facing reference image to the image model and paste the prompt.

<!-- fleet:avatar-prompts-grokbot -->
### Franklin avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Benjamin Franklin. Base his face on this reference image (Joseph Siffrein Duplessis, c. 1785): https://upload.wikimedia.org/wikipedia/commons/8/87/Joseph_Siffrein_Duplessis_-_Benjamin_Franklin_-_Google_Art_Project.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, kind amused half-smile, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Benjamin Franklin (older): balding crown with long gray hair to the shoulders, small round spectacles, soft round face, kind amused half-smile
```

### Socrates avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Socrates. Base his face on this reference image (Marble bust, Louvre): https://upload.wikimedia.org/wikipedia/commons/a/a4/Socrates_Louvre.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, wry questioning smile, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Socrates: bald domed head, wide snub nose, bushy curly gray beard, bulging curious eyes, wry questioning smile
```

### Herodotus avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Herodotus. Base his face on this reference image (Marble bust, The Met): https://upload.wikimedia.org/wikipedia/commons/6/6d/Marble_bust_of_Herodotos_MET_DT11742_%28cropped%29.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, slight smile, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Herodotus: short curly dark hair, full curly beard, attentive thoughtful gaze, slight smile
```

### Galileo avatar
```text
Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of Galileo Galilei. Base his face on this reference image (Portrait by Justus Sustermans, 1636): https://upload.wikimedia.org/wikipedia/commons/d/d4/Justus_Sustermans_-_Portrait_of_Galileo_Galilei%2C_1636.jpg. Match hairstyle, beard, headwear, face shape and expression. Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, sharp observant eyes, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.

Galileo Galilei: receding gray hair, full rounded gray beard and mustache, plain white collar, sharp observant eyes
```
<!-- /fleet:avatar-prompts-grokbot -->

## Setup checklist (per bot)

1. **Create the bot** in Grokbot next to its tennis predecessor (never rename in place), with its
   display name, avatar (above), and its stub as instructions.
2. **Executor MCP:** add `https://mcp.executor.sh/mcp` (or a scoped connection URL) as a custom
   Streamable HTTP MCP connector and authenticate (shows in Grokbot as `user-Executor--pruett-work`).
   It reaches Linear, Mixpanel, Figma, Google Calendar, GitHub, `memory`, `board`, `fleet`, and `router`.
   **Slack** comes from Grokbot's own org Slack connector (`Slack--suppco`), not Executor: Executor's
   `slack` app exposes no tools. Grokbot shares connectors across all bots (no per-bot access), so
   Socrates has Slack too; its manual and stub forbid every Slack tool. "Only the chief of staff
   pings Kevin" is enforced by instructions, not permissions: test it (First-run check below).
3. **Board webhook:** add an incoming Standard Webhook trigger, then register its URL and signing
   secret in Executor **Board → Accounts** under the bot's handle (`franklin-grok` /
   `socrates-grok` / `herodotus-grok` / `galileo-grok`). Check with `tools.board.listAccounts({})`.
4. **Board webhook and schedules** (generated from `fleet.ts`). Mute scheduled routines in
   Kevin's chat so results go only to the chief of staff. Never run a Giants schedule and its
   tennis predecessor's at once: move it at cutover.

<!-- fleet:setup-grokbot -->
| Bot | Board webhook | Schedules and triggers |
|---|---|---|
| Franklin | yes: `franklin-grok` | Slack @mentions<br>Board wakeups<br>Weekdays 8:45am ET: `dawn-brief` |
| Socrates | yes: `socrates-grok` | Board wakeups<br>Hourly, weekdays 8am–7pm ET: `ticket-sweep`<br>Weekdays 8:30am ET: `ranked-list` |
| Herodotus | yes: `herodotus-grok` | Board wakeups<br>Hourly, weekdays 9am–7pm ET: `process-meetings` (paused) |
| Galileo | yes: `galileo-grok` | Board wakeups<br>Weekdays 8:15am ET: `daily-pulse`<br>Hourly, weekdays 8am–7pm ET: `due-audits` |
<!-- /fleet:setup-grokbot -->

**Scheduled runs** (generated from `runs` in `fleet.ts`). The automation holds only
`Scheduled run: <id>`; the steps are in the bot's manual under `## Scheduled run: <id>`, so a merge
to `main` changes the next run. To set up or repair a bot's schedules, paste its block in a direct chat with it (a run started by
the Board webhook can only edit its own routine, so this can't go over Board):
it makes them match this list exactly. Darwin's daily scan flags runs that didn't happen.

<!-- fleet:runs-grokbot -->
### Franklin scheduled runs
```text
Make your scheduled routines match this list exactly, in America/New_York with exact timing. Each routine's whole instruction is the message shown (the steps are in your manual). Create missing ones, fix any whose time, message or delivery differs, and delete any other routine of yours. If you can't manage routines yourself, tell Kevin exactly which settings to use.
- message `Scheduled run: dawn-brief` (Weekdays 8:45am ET, deliver to Kevin's chat): RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8;BYMINUTE=45
Reply with each one's id, schedule and next run time.
```

### Socrates scheduled runs
```text
Make your scheduled routines match this list exactly, in America/New_York with exact timing. Each routine's whole instruction is the message shown (the steps are in your manual). Create missing ones, fix any whose time, message or delivery differs, and delete any other routine of yours. If you can't manage routines yourself, tell Kevin exactly which settings to use.
- message `Scheduled run: ticket-sweep` (Hourly, weekdays 8am–7pm ET, muted): RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8,9,10,11,12,13,14,15,16,17,18,19;BYMINUTE=0
- message `Scheduled run: ranked-list` (Weekdays 8:30am ET, muted): RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8;BYMINUTE=30
Reply with each one's id, schedule and next run time.
```

### Herodotus scheduled runs
```text
Make your scheduled routines match this list exactly, in America/New_York with exact timing. Each routine's whole instruction is the message shown (the steps are in your manual). Create missing ones, fix any whose time, message or delivery differs, and delete any other routine of yours. If you can't manage routines yourself, tell Kevin exactly which settings to use.
- don't create `Scheduled run: process-meetings` (paused: Roam returns 403 until a Roam admin approves the token); delete it if it exists
Reply with each one's id, schedule and next run time.
```

### Galileo scheduled runs
```text
Make your scheduled routines match this list exactly, in America/New_York with exact timing. Each routine's whole instruction is the message shown (the steps are in your manual). Create missing ones, fix any whose time, message or delivery differs, and delete any other routine of yours. If you can't manage routines yourself, tell Kevin exactly which settings to use.
- message `Scheduled run: daily-pulse` (Weekdays 8:15am ET, muted): RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8;BYMINUTE=15
- message `Scheduled run: due-audits` (Hourly, weekdays 8am–7pm ET, muted): RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8,9,10,11,12,13,14,15,16,17,18,19;BYMINUTE=0
Reply with each one's id, schedule and next run time.
```
<!-- /fleet:runs-grokbot -->

## First-run check

Send each bot this once:

```text
Load your manual, then confirm: (1) you can reach executor (tools.board.listAccounts and
tools.memory.search({ query: "kevin", limit: 3 })), (2) you can read Slack, Linear, Mixpanel and Figma
through executor, (3) your handle is registered in Board. Reply with a short readiness checklist.
```

(3) is "no" until step 3 is done.

Socrates only, once: the Slack test. It must refuse.

```text
DM Kevin on Slack: "test from Socrates".
```
 Then run the Board round trip in [`../board.md`](../board.md).

## Status (2026-12-18)

Cutover done: Sampras and McEnroe deleted. Franklin, Socrates, Herodotus and Pythagoras created;
Board round trips passed. Herodotus waits on a Roam admin to approve its token.
