# The agents repo (pruett/agents, private): skills, the bot fleet and the Devin
# plugin. It has its own CLI, `agents`; dot only clones it, keeps it pulled and
# asks it to link itself into ~ (~/.agents/skills, ~/.claude/skills,
# ~/.local/bin). AGENTS_DIR moves it on a machine that keeps repos elsewhere.
agents_dir="${AGENTS_DIR:-$HOME/Projects/agents}"
agents_repo="git@github.com:pruett/agents.git"

agents_present() { [[ -x "$agents_dir/bin/agents" ]]; }

# Needs this machine's GitHub SSH key; an exe.dev VM gets its key registered
# after first boot, so `dot sync` tries again every 10 minutes.
agents_clone() {
  agents_present && return 0
  mkdir -p "$(dirname "$agents_dir")"
  GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10" \
    git clone --quiet "$agents_repo" "$agents_dir" 2>/dev/null
}

# Nothing to do, and no error, on a machine without the repo.
agents_link() {
  agents_present || return 0
  "$agents_dir/bin/agents" link
}

# Pull when the checkout is on a branch with an upstream; uncommitted changes
# are kept (--autostash). A conflict only warns: fix it in the repo.
agents_pull() {
  agents_present || return 0
  git -C "$agents_dir" rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1 || return 0
  git -C "$agents_dir" pull --quiet --rebase --autostash \
    || warn "Could not pull $agents_dir; resolve it there ('git status')."
}
