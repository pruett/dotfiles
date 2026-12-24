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
  link                 Stow every package into ~, link folded directories, remove
                       stale links, then run 'agents link'
  status               Show what 'link' would change (exits 1 if anything is out of date)
  sync [--boxes]       Pull (this repo and agents), push this machine's commits, then link; --boxes then
                       runs 'dot sync' on every exe.dev box (hc machine ls)

Agent skills, the bot fleet and the Devin plugin live in ~/Projects/agents
(pruett/agents), with their own CLI: agents help. dot clones, pulls and links it.

  edit                 Open the dotfiles repo in $EDITOR
  help                 Show this help

On Linux (exe.dev VMs) the components marked 'all' or 'linux' run; first boot
runs 'dot init --headless'. In zsh, bare `dot` (a function in aliases.zsh)
cds into the repo and opens it.
USAGE
}
