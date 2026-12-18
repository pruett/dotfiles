# Agent fleet

Everything about Kevin's cross-platform agent fleet (Grokbot + Devin, bridged by Executor and Relay)
lives here. Bots are named for the **Shoulders of Giants** theme ([`naming.md`](naming.md)). If it's about the fleet and it isn't a bot's own operating manual, it belongs in this
folder.

Files refer to bots by **role id** (`chief-of-staff`, `tech-lead`, `builder`, …); names live only in
[`roster.md`](roster.md), so changing the naming theme touches one table.

## Start here

| File | What's in it |
|---|---|
| [`roster.md`](roster.md) | All 12 roles: current name, platform, Relay handle, manual, phase, live status; legacy bots |
| [`topology.md`](topology.md) | Who talks to whom (Relay, Devin Bot-to-Bot, Slack), the notification law |
| [`rollout.md`](rollout.md) | Where we are, the side-by-side changeover from legacy bots, phases V1–V3 and exit gates |
| [`relay.md`](relay.md) | Registered handles, how to register a bot, the round-trip test |
| [`setup/grokbot.md`](setup/grokbot.md) | Grokbot instruction stubs, connectors, schedules, first-run check |
| [`setup/devin.md`](setup/devin.md) | Devin instruction stubs, plugin, secrets, Bot-to-Bot, tech-lead bootstrap |
| [`avatars/`](avatars/AVATARS.md) | The one avatar style, prompt, per-bot faces, and `pixelate.py` |
| [`naming.md`](naming.md) | The **Shoulders of Giants** theme: rules for naming new bots, why each name, the bench |
| [`decisions.md`](decisions.md) | Dated log of what was decided and why |
| [`open-issues.md`](open-issues.md) | Known problems and their fixes |
| [`HANDOFF.md`](HANDOFF.md) | Where the work stands and what to do next, for a new session |
| [`council/`](council/FINAL_FLEET_SPEC.md) | The original 5-agent design council: brief, debate, and the full spec |

## Where the rest lives

- **Bot manuals:** `.plugins/grokbot/skills/bot-*` (Grok bots read them from GitHub `main` on every
  run) and `.plugins/devin/skills/bot-*` (published to Devin as the `pruett` plugin with
  `dot skills publish`, which opens a PR on `SuppleCo/ai-tools`).
- **Shared SDLC skills** the Devin bots run: `.skills/sdlc-*` (render with `dot skills sync`).
- **Executor apps** (`memory`, `relay`): `~/Projects/personal/executor-apps`.

## Changing the fleet

1. Edit here (and the manual, if behavior changes).
2. Log the decision in `decisions.md`; update `roster.md` status.
3. Grok manual change: push to `main`. Devin manual change: push, then `dot skills publish` and merge
   the PR.
