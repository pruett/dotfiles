# Grokbot bots

Operating manuals for Kevin's Grokbot bots (`skills/bot-<name>/SKILL.md`) and the setup guide with
each bot's instructions stub (`bots/README.md`). Lives under a dot-directory so `dot link` doesn't
stow it into `~`; `bot-*` skills are never linked into `home/.agents/skills`.

Grokbot has no plugin system: each bot's stub fetches its manual from this public repo
(`raw.githubusercontent.com/pruett/dotfiles/main/...`), so a push to `main` updates the bots.
