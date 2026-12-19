# dot help.

usage() {
  cat <<'USAGE'
Usage: dot <command>

Set up, update and check this machine:
  init [options]       Install every component (new machine); safe to rerun
  update [options]     Pull this repo, then update every component
  doctor [options]     Check every component; exits 1 if a required one fails
  components           List components in run order, with platform and update step

  Options: --only a,b and --skip a,b (names from 'dot components');
  init and update also take --dry-run, and --headless (never prompt).

Packages (packages/bundle, the Brewfile):
  package add <name> [cask]   Install and add to packages/bundle
  package remove <name>       Remove from packages/bundle, then ask to uninstall
  package list                packages/bundle entries, with what's installed
  package check               What packages/bundle lists but isn't installed
  package ... --linux         The same for packages/apt (exe.dev VMs, Ubuntu);
                              from the Mac it only edits the file

Links and sync:
  link                 Stow every package into ~, link folded directories and
                       agent skills (~/.claude/skills), remove stale links
  status               Show what 'link' would change (exits 1 if anything is out of date)
  sync [--boxes]       Pull, push this machine's commits, then link; --boxes then
                       runs 'dot sync' on every exe.dev box (hc machine ls)

Skills:
  skills [list]           List agent skills with short descriptions
  skills sync [--check]   Render .skills/ templates to local and Devin plugin targets
  skills publish [...]    Publish .plugins/devin to SuppleCo/ai-tools (plugins/pruett) via PR
  skills pull [--apply]   Backport changes merged in SuppleCo/ai-tools (nightly via CI)
  skills add <source>     Add skills from a path, URL, or GitHub repository
  skills update [...]     Update all lockfile-managed skills, or only the named ones

Agent fleet (.agent-fleet/fleet.ts):
  agent-fleet render      Write bot manuals and fleet doc tables from fleet.ts
  agent-fleet check       Exit 1 if they are out of date with fleet.ts (CI)
  agent-fleet open        Render, then open the interactive fleet map (fleet.html)

  edit                 Open the dotfiles repo in $EDITOR
  help                 Show this help

On Linux (exe.dev VMs) the components marked 'all' or 'linux' run; first boot
runs 'dot init --headless'. In zsh, bare `dot` (a function in aliases.zsh)
cds into the repo and opens it.
USAGE
}
