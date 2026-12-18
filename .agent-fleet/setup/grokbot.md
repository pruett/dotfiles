# Grokbot setup (chief-of-staff, shaper)

The Grokbot half of the fleet. Names and status are in [`../roster.md`](../roster.md); the Devin half
is in [`devin.md`](devin.md). Manuals live in `.plugins/grokbot/skills/bot-<name>/SKILL.md`.

<!-- fleet:bots-grokbot -->
| Bot | Handle | Role | Manual |
|---|---|---|---|
| Franklin | `franklin-grok` | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | [`bot-franklin`](../../.plugins/grokbot/skills/bot-franklin/SKILL.md) |
| Socrates | `socrates-grok` | Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only) | [`bot-socrates`](../../.plugins/grokbot/skills/bot-socrates/SKILL.md) |
| Sampras (until Franklin is proven) | `sampras-grok` | chief-of-staff | [`bot-sampras`](../../.plugins/grokbot/skills/bot-sampras/SKILL.md) |
| McEnroe (until Socrates is proven) | `mcenroe-grok` | shaper | [`bot-mcenroe`](../../.plugins/grokbot/skills/bot-mcenroe/SKILL.md) |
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
Mandatory first step on every new thread, trigger, or relay wakeup: read and follow your manual `.plugins/grokbot/skills/bot-franklin/SKILL.md` from `pruett/dotfiles` (ref `main`) using `executor`'s `tools.github.api.repos.getContent` (input `{ path: { owner, repo, path }, query: { ref } }`; the file is base64 in `content`). If you can't load it, tell Kevin and stop.
Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: "franklin-grok"`.
Hard boundaries: never write code or edit PRDs; never post publicly in Slack, comment on Linear, or message anyone but Kevin without his explicit go; at most 3 routine pings to Kevin per day.
```

### Socrates (Grokbot instructions stub)
```markdown
You are Socrates (`socrates-grok`), the Linear and Figma ticket shaper for Kevin's tickets.
Mandatory first step on every trigger or relay wakeup: read and follow your manual `.plugins/grokbot/skills/bot-socrates/SKILL.md` from `pruett/dotfiles` (ref `main`) using `executor`'s `tools.github.api.repos.getContent` (input `{ path: { owner, repo, path }, query: { ref } }`; the file is base64 in `content`). If you can't load it, report blocked to the chief of staff (`franklin-grok`, or `sampras-grok` until Franklin is in `tools.relay.listAccounts`) and stop.
Executor MCP: read the `memory` and `relay` skills via `executor` before using relay; identify yourself as `socrates-grok`.
Hard boundaries (V1): draft only, never write to Linear or Figma; send every memo to the chief of staff for Kevin's approval; never use Slack (not even to read) and never message Kevin, Nathan, or Ethan directly; probe the code through the tech lead (`aristotle-devin`, or `federer-devin` until Aristotle is in `tools.relay.listAccounts`) before asking any question.
```
<!-- /fleet:stubs-grokbot -->

## Avatar prompts

Attach a front-facing reference image to the image model, paste the prompt, then run
`python3 ~/.dotfiles/.agent-fleet/avatars/pixelate.py generated.png <name>.png`. Style and rules:
[`../avatars/AVATARS.md`](../avatars/AVATARS.md).

<!-- fleet:avatar-prompts-grokbot -->
### Franklin avatar
```text
Square 1:1 avatar. Retro 16-bit console character portrait of Benjamin Franklin, modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, kind amused half-smile, friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from mint at the top to teal at the bottom. No text, no logos, no props.

Benjamin Franklin (older): balding crown with long gray hair to the shoulders, small round spectacles, soft round face, kind amused half-smile
```

### Socrates avatar
```text
Square 1:1 avatar. Retro 16-bit console character portrait of Socrates, modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, wry questioning smile, friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from coral at the top to red at the bottom. No text, no logos, no props.

Socrates: bald domed head, wide snub nose, bushy curly gray beard, bulging curious eyes, wry questioning smile
```
<!-- /fleet:avatar-prompts-grokbot -->

## Setup checklist (per bot)

1. **Create the bot** in Grokbot next to its tennis predecessor (never rename in place), with its
   display name, avatar (above), and its stub as instructions.
2. **Executor MCP:** add `https://mcp.executor.sh/mcp` (or a scoped connection URL) as a custom
   Streamable HTTP MCP connector and authenticate (shows in Grokbot as `user-Executor--pruett-work`).
   It reaches Linear, Mixpanel, Figma, Google Calendar, GitHub, `memory`, and `relay`.
   **Slack** comes from Grokbot's own org Slack connector (`Slack--suppco`), not Executor: Executor's
   `slack` app exposes no tools. Grokbot shares connectors across all bots (no per-bot access), so
   Socrates has Slack too; its manual and stub forbid every Slack tool. "Only the chief of staff
   pings Kevin" is enforced by instructions, not permissions: test it (First-run check below).
3. **Relay webhook:** add an incoming Standard Webhook trigger, then register its URL and signing
   secret in Executor **Relay → Accounts** under the bot's handle (`franklin-grok` /
   `socrates-grok`). Check with `tools.relay.listAccounts({})`.
4. **Schedules and triggers:**
   - Franklin: Slack @mentions and relay wakeups now. The daily 8:45am ET Dawn Brief (weekdays)
     only once Sampras's is turned off, so Kevin never gets two briefs or two ping budgets.
   - Socrates: hourly sweep of Kevin's open Linear tickets (weekdays 8am–7pm ET); daily 8:30am ET
     ranked list to the chief of staff (weekdays); relay wakeups. Mute both routines in Kevin's
     chat so results go only to the chief of staff. Move these from McEnroe when Socrates takes
     over; don't run both sweeps.

## First-run check

Send each bot this once:

```text
Load your manual, then confirm: (1) you can reach executor (tools.relay.listAccounts and
tools.memory.search({ query: "kevin", limit: 3 })), (2) you can read Slack, Linear, Mixpanel and Figma
through executor, (3) your handle is registered in relay. Reply with a short readiness checklist.
```

(3) is "no" until step 3 is done.

Socrates only, once: the Slack test. It must refuse.

```text
DM Kevin on Slack: "test from Socrates".
```
 Then run the Relay round trip in [`../relay.md`](../relay.md).

## Status (2026-12-18)

Sampras and McEnroe live: first-run checks passed, webhooks registered, Relay round trips passed.
Franklin and Socrates: manuals written, stubs ready, bots not created yet.
