# Devin plugin

Personal [Devin plugin](https://docs.devin.ai/cli/extensibility/plugins/overview). It lives under a dot-directory so `dot link` doesn't stow it into `~`.

```
.devin-plugin/plugin.json   manifest (only `name` is required)
skills/sdlc-*/              SDLC phase skills (rendered from `.skills/` via `dot skills sync`)
skills/bot-*/               Devin bot operating manuals (`bot-k2`, `bot-builder`, `bot-verifier`)
skills/<sub-skill>/         Curated vendor sub-skills mirrored by `dot skills sync` + Devin `no-comments`
bots/README.md              Permanent Devin UI stubs, permissions checklist, and K2 memory bootstrap
```

## Sharing skills with `~/.agents/skills`

Three patterns:

1. **Conditional template (different for local vs. Devin Cloud):** put the canonical file in
   `.skills/<name>/` using `<!-- if:local -->` / `<!-- if:devin -->` / `<!-- else -->` /
   `<!-- endif -->` blocks, then run `dot skills sync` (or `dot link`) to render both
   `home/.agents/skills/<name>/` and `.plugins/devin/skills/<name>/`.
2. **Curated vendor sub-skill (installed via `dot skills add|update`):** list its name in
   `devin_shared_skills` in `dot/lib/links.sh`. `dot skills sync` (and `dot skills update`)
   mirrors it from `home/.agents/skills/<name>/` into `.plugins/devin/skills/<name>/`.
3. **Devin-only skill (`bot-*`, `no-comments`):** lives directly in `.plugins/devin/skills/<name>/`
   and is skipped by `link_plugin_skills` so local harnesses are unaffected. Any other skill placed
   here is symlinked back into `home/.agents/skills/<name>/` by `dot link`.

## Publish to `SuppleCo/ai-tools` (`pruett` plugin)

Devin Cloud in the `SuppleCo` org does not have write access to `pruett/dotfiles`, so this plugin
is published to `SuppleCo/ai-tools` under `plugins/pruett/` (plugin name `pruett`), where Devin
can open PRs back against it during `/sdlc-learn` without affecting the org-wide `suppco` plugin
in `devin/`:

```bash
dot skills sync                 # render .skills/ + mirror vendor skills into .plugins/devin/
dot skills publish [--dry-run]  # open/update PR to SuppleCo/ai-tools (guards against clobbering Devin PRs)
dot skills pull [--apply]       # inspect or backport Devin-authored PRs merged into SuppleCo/ai-tools
```

Pushes to `pruett/dotfiles` `main` touching `.plugins/devin/**`, `.skills/**`, or `dot/lib/links.sh`
also run `.github/workflows/publish-devin-plugin.yml` automatically (requires the `AI_TOOLS_PR_TOKEN`
repo secret scoped to `SuppleCo/ai-tools`).

## Install

CLI (Personal scope by default):

```bash
devin plugins install SuppleCo/ai-tools#plugins/pruett
devin plugins update pruett   # re-fetch latest HEAD
```

Web app: **Customize → Plugins → Personal → Add plugin → From repository**, then enter
`https://github.com/SuppleCo/ai-tools` with subpath `plugins/pruett`. Never install it at
Organization scope.

New cloud sessions pick up merges to `SuppleCo/ai-tools` `main`. Use **Reindex plugins** in plugin
settings to refresh the Customize listing.

## Automations

Devin Automations (schedule, Slack, GitHub, Linear and webhook triggers) are set up in the web app, not shipped in a plugin. See https://docs.devin.ai/product-guides/automations.

