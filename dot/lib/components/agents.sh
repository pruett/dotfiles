# The agents repo: skills, bot fleet and Devin plugin, cloned to
# ~/Projects/agents and linked into ~ by its own `agents` CLI (lib/agents.sh).
# Optional: a machine without access to the private repo only loses the skills.
define_component agents all optional "Agent skills and fleet (pruett/agents)"

component_agents_install() {
  if ! agents_clone; then
    mark_warn "Could not clone $agents_repo to $agents_dir (is this machine's SSH key on GitHub?)"
    return 0
  fi
  agents_link || return 1
  mark_ok "$agents_dir linked ($(find "$agents_dir/skills" -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ') skills)"
}

component_agents_update() {
  agents_clone || { mark_warn "Could not clone $agents_repo to $agents_dir"; return 0; }
  agents_pull
  agents_link || return 1
  mark_ok "$agents_dir is at $(git -C "$agents_dir" log -1 --format='%h %s')"
}

component_agents_check() {
  check_item --warn --hint "dot init --only agents" "$agents_dir is cloned" agents_present || return 0
  agents_present || return 0
  check_item --warn --hint "agents link" "agents status is clean" "$agents_dir/bin/agents" status
}
