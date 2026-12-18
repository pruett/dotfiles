# Devin plugin

Personal [Devin plugin](https://docs.devin.ai/cli/extensibility/plugins/overview). It lives under a dot-directory so `dot link` doesn't stow it into `~`.

```
.devin-plugin/plugin.json   manifest (only `name` is required)
skills/sdlc-*/              7 SDLC phase skills (rendered from `.skills/` via `dot skills sync`)
skills/bot-*/               Devin bot operating manuals, generated from .agent-fleet/manuals/ by `dot agent-fleet render`:
                            Giants fleet (`bot-aristotle`, `bot-archimedes`, `bot-turing`, `bot-darwin`, `bot-edison`,
                            `bot-hammurabi`, `bot-gutenberg`, `bot-euclid`),
                            plus the tennis triad (`bot-federer`, `bot-alcaraz`, `bot-djokovic`) and legacy triad
                            (`bot-k2`, `bot-builder`, `bot-verifier`) kept until retirement
```

Fleet roster, topology, Devin UI stubs, permissions and bootstrap prompts live in
`.agent-fleet/` in `pruett/dotfiles` (setup: `.agent-fleet/setup/devin.md`).

21 skills total (`sdlc-*` and `bot-*`), with no mirrored vendor sub-skills.

## Sharing skills with `~/.agents/skills`

Two patterns:

1. **Conditional template (different for local vs. Devin Cloud):** put the canonical file in
   `.skills/<name>/` using `<!-- if:local -->` / `<!-- if:devin -->` / `<!-- else -->` /
   `<!-- endif -->` blocks, then run `dot skills sync` (or `dot link`) to render both
   `home/.agents/skills/<name>/` and `.plugins/devin/skills/<name>/` (used by the 7 `sdlc-*` skills).
2. **Devin-only skill (`bot-*`, or listed in `devin_only_skills`):** lives directly in
   `.plugins/devin/skills/<name>/` and is skipped by `link_plugin_skills` so local harnesses are
   unaffected (used by the `bot-*` manuals). Any other skill placed here is symlinked back into
   `home/.agents/skills/<name>/` by `dot link`. (To mirror an upstream vendor skill from
   `home/.agents/skills/` into the plugin, add its name to `devin_shared_skills` in
   `dot/lib/links.sh`; currently empty.)

## Publish to `SuppleCo/ai-tools` (`pruett` plugin)

Devin Cloud in the `SuppleCo` org does not have write access to `pruett/dotfiles`, so this plugin
is published to `SuppleCo/ai-tools` under `plugins/pruett/` (plugin name `pruett`), where Devin
can open PRs back against it during `/sdlc-learn`:

```bash
dot skills sync                 # render .skills/ templates into home/.agents/skills/ and .plugins/devin/skills/
dot skills publish [--dry-run]  # open/update PR to SuppleCo/ai-tools (guards against clobbering Devin PRs)
dot skills pull [--apply]       # inspect or backport ai-tools changes dotfiles lacks (3-way merge)
```

Devin's PRs to `plugins/pruett` are proposals and are not merged in `SuppleCo/ai-tools`.
`.github/workflows/backport-devin-plugin.yml` runs hourly: for each open proposal it opens a
`backport/ai-tools-<n>` PR here, and closes the proposal once dotfiles has the change (or once that
PR is closed unmerged). Merging the backport PR publishes it through `sync/dotfiles-pruett`.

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

