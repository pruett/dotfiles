# dot agent-fleet: render the agent fleet from .agent-fleet/fleet.ts.

# fleet.ts is the one source for bot names, handles, status, stubs and avatars.
# render.ts writes the Giants bot manuals (from .agent-fleet/manuals/<role>.md)
# and the generated <!-- fleet:NAME --> sections of the .agent-fleet docs.
cmd_agent_fleet() {
  local sub="${1:-render}"
  [[ $# -gt 0 ]] && shift
  command -v node >/dev/null 2>&1 || fail "node not found; run 'mise install' (dot agent-fleet needs Node 22.18+)."
  case "$sub" in
    render)
      [[ $# -eq 0 || ( $# -eq 1 && "$1" == "--check" ) ]] || fail "Usage: dot agent-fleet render [--check]"
      node "$repo_root/.agent-fleet/render.ts" "$@"
      ;;
    check) node "$repo_root/.agent-fleet/render.ts" --check ;;
    *) fail "Usage: dot agent-fleet render [--check] | dot agent-fleet check" ;;
  esac
}
