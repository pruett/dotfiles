# Global agent skills

Skills live in this dotfiles package so GNU Stow exposes them at
`~/.agents/skills`, which Codex and Pi discover directly. The adjacent
`.skill-lock.json` is managed by `dot skills`.

`dot skills` runs the upstream `skills` CLI against this package's `home/`
directory; `dot link` does the linking into `~` (see the root README). `~/.agents/skills` is a single symlink to this folder, so added
and updated skills appear immediately:

```sh
dot skills add <source> [options]  # Add from a path, URL, or GitHub repository
dot skills                         # List skills with short description snippets
dot skills update                  # Update every lockfile-managed skill
dot skills update herdr            # Update one skill
dot link                           # Link every skill into ~/.claude/skills
dot sync                           # Pull, push and relink (this Mac; --boxes for exe.dev)
```

For example:

```sh
dot skills add https://github.com/herdrdev/herdr --skill herdr
```

`dot skills add` supplies `--global --agent zed --yes`, and `add`/`update` relink
`~/.claude/skills` afterwards.

Codex skips symlinked `SKILL.md` files, which is why `dot` links
`~/.agents/skills` as one directory symlink rather than file by file.

Hand-written skills (not in the lockfile) live here too, e.g. `pr`,
`worktrees`, and `rex`. A skill that ships a CLI keeps it inside the skill, so
copying the skill folder carries everything: the code in `scripts/`, its
default config beside it, and a relative symlink in `home/.local/bin` pointing
at the script so Stow puts it on `PATH` (`worktrees` is the example). After
adding one, run `dot link` for the CLI and the Claude Code links.

Retired and third-party skills kept purely as source material live outside
`home/` in `.reference/<source>/skills/` (`pstack`, `mattpocock`, `kitlangton`,
`humanlayer`); they are never stowed into `~` or loaded by agents.

`zed` is used as the installer target because its global skill directory is the
shared `~/.agents/skills` directory. `dot link` creates one relative
symlink per skill in `~/.claude/skills/<skill>` (not in this repo, since Claude
Code writes its own files there).

Codex and Pi need no sync. The upstream CLI still auto-detects Pi and links
updated skills into `~/.pi/agent/skills`; `dot` prunes those redundant
links after `dot skills add` and `update`.

Existing non-symlink files and directories are never overwritten. Managed links whose central skills have been removed are cleaned
up during sync.

Skills that differ between local harnesses and Devin Cloud keep their canonical templates under
`.skills/<name>/` (using `<!-- if:local -->` / `<!-- if:devin -->` blocks) and are rendered to
both `home/.agents/skills/<name>/` and `.plugins/devin/skills/<name>/` by `dot skills sync` (and
`dot link`). Identical skills bundled under `.plugins/<plugin>/skills/` without a `.skills/`
template keep their real files there and are symlinked into `home/.agents/skills/`.

`.plugins/devin/` is published to `SuppleCo/ai-tools` (`plugins/pruett/`, plugin name `pruett`)
via `dot skills publish` and `.github/workflows/publish-devin-plugin.yml`, so Devin bots have PR
write access without touching `pruett/dotfiles`. Dotfiles stays the only source: Devin's PRs to
`plugins/pruett` are proposals, never merged there. `.github/workflows/backport-devin-plugin.yml`
(hourly) turns each into a dotfiles PR (`dot skills pull --apply`, a 3-way merge against the last
publish) and closes the proposal once dotfiles has it; merging publishes it back.
