# Grokbot bots

Operating manuals for Kevin's Grokbot bots (`skills/bot-<name>/SKILL.md`). Lives under a
dot-directory so `dot link` doesn't stow it into `~`; `bot-*` skills are never linked into
`home/.agents/skills`.

Grokbot has no plugin system: each bot's instructions stub reads its manual from this repo through
Executor's GitHub app, so a push to `main` updates the bots.

Fleet roster, topology, setup steps and stubs live in [`.agent-fleet/`](../../.agent-fleet/README.md)
(setup: [`.agent-fleet/setup/grokbot.md`](../../.agent-fleet/setup/grokbot.md)).
