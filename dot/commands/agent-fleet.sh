# dot agent-fleet: render and set up the agent fleet from .agent-fleet/fleet.ts.

# fleet.ts is the one source for every bot's name, handle, status, stub, access,
# schedules and avatar. render.ts writes the bot manuals (from
# .agent-fleet/manuals/<role>.md) and fleet.html, the interactive map (from
# .agent-fleet/viz/template.html), and prints one bot's setup steps.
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
    open)
      node "$repo_root/.agent-fleet/render.ts"
      if command -v open >/dev/null 2>&1; then open "$repo_root/.agent-fleet/fleet.html"
      else echo "$repo_root/.agent-fleet/fleet.html"; fi
      ;;
    setup) node "$repo_root/.agent-fleet/render.ts" setup "${1:-}" ;;
    *) fail "Usage: dot agent-fleet render [--check] | check | open | setup <bot>" ;;
  esac
}
