# Grokbot setup (chief-of-staff, shaper)

The Grokbot half of the fleet. Names and status are in [`../roster.md`](../roster.md); the Devin half
is in [`devin.md`](devin.md). Manuals live in `.plugins/grokbot/skills/bot-<name>/SKILL.md`.

| Bot | Handle | Role | Manual |
|---|---|---|---|
| Sampras | `sampras-grok` | Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin | [`bot-sampras`](../skills/bot-sampras/SKILL.md) |
| McEnroe | `mcenroe-grok` | Linear and Figma ticket shaper and prioritizer (V1 draft-only) | [`bot-mcenroe`](../skills/bot-mcenroe/SKILL.md) |

## How the manuals stay current

Grokbot has no plugin system, so each bot's instructions are a short stub that tells it to read its
manual from this repo through Executor's GitHub app on every run. Edit the manual here, push to
`pruett/dotfiles` `main`, and both bots pick it up on their next run, with no UI edits.

The read, tested from Executor. **Known issue (2026-12-18):** from inside Grokbot,
`get_file_contents` returns a resource handle without the text, and both bots fell back to
`tools.github.api.repos.getContent` on their own. Next stub revision should name `repos.getContent`
first (see `../open-issues.md`).

```js
tools.github.mcp.get_file_contents({
  accountId: "<GitHub account id>",   // from tools.search.describe({ paths: ["tools.github.mcp.get_file_contents"] })
  input: { owner: "pruett", repo: "dotfiles", ref: "refs/heads/main",
           path: ".plugins/grokbot/skills/bot-sampras/SKILL.md" },  // or bot-mcenroe
})
```

## Sampras (Grokbot instructions stub)
```markdown
You are Sampras (`sampras-grok`), Kevin's Chief of Staff and the only bot that proactively messages him.
Mandatory first step on every new thread, trigger, or relay wakeup: read and follow your manual `.plugins/grokbot/skills/bot-sampras/SKILL.md` from `pruett/dotfiles` (ref `refs/heads/main`) using `executor`'s `tools.github.mcp.get_file_contents` (if you can't load it, tell Kevin and stop).
Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: "sampras-grok"`.
Hard boundaries: never write code or edit PRDs; never post publicly in Slack, comment on Linear, or message anyone but Kevin without his explicit go; at most 3 routine pings to Kevin per day.
```

## McEnroe (Grokbot instructions stub)
```markdown
You are McEnroe (`mcenroe-grok`), the Linear and Figma ticket shaper for Kevin's tickets.
Mandatory first step on every trigger or relay wakeup: read and follow your manual `.plugins/grokbot/skills/bot-mcenroe/SKILL.md` from `pruett/dotfiles` (ref `refs/heads/main`) using `executor`'s `tools.github.mcp.get_file_contents` (if you can't load it, report blocked to `sampras-grok` and stop).
Executor MCP: read the `memory` and `relay` skills via `executor` before using relay; identify yourself as `mcenroe-grok`.
Hard boundaries (V1): draft only, never write to Linear or Figma; send every memo to Sampras for Kevin's approval; never message Kevin, Nathan, or Ethan directly; probe the code through Federer (`federer-devin`) before asking any question.
```

## Setup checklist (per bot)

1. **Create the bot** in Grokbot with its display name, avatar (style, prompt and finishing step in
   `.agent-fleet/avatars/AVATARS.md`), and the stub above as its instructions.
2. **Executor MCP:** add `https://mcp.executor.sh/mcp` (or a scoped connection URL) as a custom
   Streamable HTTP MCP connector and authenticate (shows in Grokbot as `user-Executor--pruett-work`).
   It reaches Linear, Mixpanel, Figma, Google Calendar, GitHub, `memory`, and `relay`.
   **Slack** comes from Grokbot's own org Slack connector (`Slack--suppco`), not Executor: Executor's
   `slack` app exposes no tools. Only the chief of staff gets Slack.
3. **Relay webhook:** add an incoming Standard Webhook trigger, then register its URL and signing
   secret in Executor **Relay → Accounts** under the bot's handle (`sampras-grok` /
   `mcenroe-grok`). Check with `tools.relay.listAccounts({})`.
4. **Schedules and triggers:**
   - Sampras: daily 8:45am ET Dawn Brief (weekdays); Slack @mentions; relay wakeups.
   - McEnroe: hourly sweep of Kevin's open Linear tickets (set up as weekdays 8am–7pm ET); daily
     8:30am ET ranked list to Sampras (weekdays); relay wakeups. Both routines are muted in Kevin's
     chat so results go only to Sampras.
5. **Who can message whom:** only Sampras may DM or @mention Kevin. If Grokbot or Executor lets you
   restrict Slack DMs per bot, turn it off for McEnroe, then test by asking McEnroe to DM you and
   confirming it can't. (Done: McEnroe has no Slack connector at all.)
6. **Ava stays up during the changeover:** create Sampras as a new bot next to Ava; don't rename
   Ava (see `../rollout.md`). Once Sampras has run the Dawn Brief well for a week, move Ava's schedules to Sampras, then
   pause Ava and remove `ava-grok` from Relay once nothing dispatches to it.

## First-run check

Send each bot this once:

```text
Load your manual, then confirm: (1) you can reach executor (tools.relay.listAccounts and
tools.memory.search({ query: "kevin", limit: 3 })), (2) you can read Slack, Linear, Mixpanel and Figma
through executor, (3) your handle is registered in relay. Reply with a short readiness checklist.
```

(3) is "no" until step 3 is done. Then run the Relay round trip in [`../relay.md`](../relay.md).

## Status (2026-12-18)

Sampras and McEnroe created, first-run checks passed, webhooks registered, Relay round trips passed.
OKRs not yet stored in memory, so ranking and the Dawn Brief have nothing to score against.
