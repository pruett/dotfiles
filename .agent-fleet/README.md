# Agent fleet

Everything about Kevin's cross-platform agent fleet (Grokbot + Devin, bridged by Executor and Relay)
lives here. Bots are named for the **Shoulders of Giants** theme ([`naming.md`](naming.md)). If it's about the fleet and it isn't a bot's own operating manual, it belongs in this
folder.

**The fleet is code.** [`fleet.ts`](fleet.ts) is the one source for every bot's role, name,
platform, Relay handle, predecessor, status, instructions stub and avatar. `dot agent-fleet render` fans it
out to the bot manuals and to every `<!-- fleet:NAME -->` section of these docs; `dot agent-fleet check`
(also run in CI) fails if anything is out of date. Never edit generated text by hand. Prose
outside the markers is still hand-written, and refers to bots by **role id** (`chief-of-staff`,
`tech-lead`, `builder`, …).

## Start here

| File | What's in it |
|---|---|
| [`fleet.ts`](fleet.ts) | The fleet as data: edit this, then `dot agent-fleet render` |
| [`manuals/`](manuals) | Manual templates per role (`{{tech-lead.name}}`, `{{shaper.ref}}`, `{{changeover: …}}`); `render.ts` writes them to `.plugins/<platform>/skills/bot-<name>/` |
| [`fleet.html`](fleet.html) | The interactive map: every bot, its responsibilities, and how they talk through Executor. Generated from `fleet.ts` and [`viz/template.html`](viz/template.html); open it with `dot agent-fleet open` |
| [`roster.md`](roster.md) | All 12 roles: current name, platform, Relay handle, manual, phase, live status; legacy bots |
| [`topology.md`](topology.md) | Who talks to whom (Relay, Devin Bot-to-Bot, Slack; the table is generated from `channels` in `fleet.ts`), the notification law |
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

- **Bot manuals:** generated from `manuals/<role>.md` (plus each stub's rules from `fleet.ts`) into
  `.plugins/<platform>/skills/bot-*`. Every bot, Grok and Devin, loads its manual on every run with
  `tools.fleet.boot` (served from Executor's SWR cache), which reads this repo's `main` (source:
  `~/Projects/personal/executor-apps/apps/fleet`). A merge to `main` reaches every bot on its
  next run; the pasted stub is only the bot's intro and that loader. `dot skills publish` still
  ships the `pruett` plugin, which wires Executor into Devin.
- **Shared SDLC skills** the Devin bots run: `.skills/sdlc-*` (render with `dot skills sync`).
- **Executor apps** (`memory`, `board`, `fleet`, `router`): `~/Projects/personal/executor-apps`.

## Changing the fleet

1. **Data** (a name, handle, status, Relay test, stub, avatar, a bot retiring): edit `fleet.ts`.
   **Behavior:** edit the role's template in `manuals/`. The tennis and legacy manuals are frozen
   hand-written files; they go away when their bots retire.
2. Run `dot agent-fleet render`, then log the decision in `decisions.md`.
3. Commit and push to `main`: every bot (Grok and Devin) reads its manual from there on its next
   `boot`. When `.plugins/devin/` changes, CI (`publish-devin-plugin.yml`) also opens a one-way
   sync PR to `SuppleCo/ai-tools` (`plugins/pruett`). Bots proposing fleet/skill edits open PRs
   directly on `pruett/dotfiles` via `tools.fleet.proposeChange`, and CI renders the
   generated files onto the PR branch automatically.

Retiring a tennis bot: delete its `liveAs` in `fleet.ts` and render; every "or `<tennis handle>`
until …" fallback disappears from the manuals and stubs on its own.
