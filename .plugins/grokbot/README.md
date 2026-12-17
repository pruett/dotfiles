# Grokbot bots

Operating manuals for Kevin's Grokbot bots (`skills/bot-<name>/SKILL.md`) and the setup guide with
each bot's instructions stub (`bots/README.md`). Lives under a dot-directory so `dot link` doesn't
stow it into `~`; `bot-*` skills are never linked into `home/.agents/skills`.

Grokbot has no plugin system: each bot's stub reads its manual from this repo through Executor's
GitHub app (`tools.github.mcp.get_file_contents`), so a push to `main` updates the bots.
