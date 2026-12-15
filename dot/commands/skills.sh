# dot skills: add, list and update agent skills with the upstream `skills` CLI.

run_skills_cli() {
  # The skills CLI stores its global lock at $XDG_STATE_HOME/skills/.skill-lock.json
  # when that variable is set. Clear it so the lock resolves to
  # $managed_home/.agents/.skill-lock.json and stays tracked in this repo.
  npm_config_cache="$npm_cache" HOME="$managed_home" \
    command env -u XDG_STATE_HOME npx --yes skills "$@"
}

# The upstream CLI auto-detects Pi and Claude Code under $managed_home and links
# updated skills into .pi/agent/skills and .claude/skills inside this repo. Pi
# reads ~/.agents/skills directly and link_claude_skills owns ~/.claude/skills,
# so drop those links to keep them out of the repo.
prune_agent_links() {
  local dir link
  for dir in "$managed_home/.pi/agent/skills" "$managed_home/.claude/skills"; do
    [[ -d "$dir" && ! -L "$dir" ]] || continue
    for link in "$dir"/*; do
      [[ -L "$link" ]] || continue
      case "$(readlink "$link")" in
        */.agents/skills/*) rm "$link" ;;
      esac
    done
    rmdir "$dir" 2>/dev/null || true
  done
}

list_skills() {
  local skill_file name description found=false

  for skill_file in "$managed_home/.agents/skills"/*/SKILL.md; do
    [[ -f "$skill_file" ]] || continue
    found=true
    name="$(basename "$(dirname "$skill_file")")"
    description="$(awk '
      function clean(value) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
        if (value ~ /^".*"$/ || value ~ /^\047.*\047$/) {
          value = substr(value, 2, length(value) - 2)
        }
        return value
      }
      NR == 1 && $0 == "---" { frontmatter = 1; next }
      frontmatter && collecting && /^[[:space:]]+/ {
        line = clean($0)
        description = description (description ? " " : "") line
        next
      }
      frontmatter && collecting { collecting = 0; print description; exit }
      frontmatter && $0 == "---" { exit }
      frontmatter && /^description:[[:space:]]*/ {
        sub(/^description:[[:space:]]*/, "")
        if ($0 ~ /^[>|][-+]?[[:space:]]*$/) {
          collecting = 1
          next
        }
        print clean($0)
        exit
      }
      END { if (collecting) print description }
    ' "$skill_file")"

    description="${description//$'\n'/ }"
    if [[ ${#description} -gt 80 ]]; then
      description="${description:0:77}..."
    elif [[ -z "$description" ]]; then
      description="(no description)"
    fi
    printf '%-24s %s\n' "$name" "$description"
  done

  if [[ "$found" == false ]]; then
    printf 'No skills installed.\n'
  fi
}

cmd_skills() {
  local sub="${1:-list}"
  [[ $# -gt 0 ]] && shift
  case "$sub" in
    sync)
      if [[ "${1:-}" == "--check" ]]; then
        [[ $# -eq 1 ]] || fail "Usage: dot skills sync [--check]"
        sync_rendered_skills --check
        return $?
      fi
      [[ $# -eq 0 ]] || fail "Usage: dot skills sync [--check]"
      sync_rendered_skills
      link_plugin_skills
      link_claude_skills
      return 0
      ;;
    publish)
      cmd_skills_publish "$@"
      return $?
      ;;
    pull)
      cmd_skills_pull "$@"
      return $?
      ;;
  esac
  link_plugin_skills
  case "$sub" in
    list|ls)
      [[ $# -eq 0 ]] || fail "Usage: dot skills list"
      list_skills
      ;;
    add)
      [[ $# -gt 0 ]] || fail "Usage: dot skills add <source> [options]"
      run_skills_cli add "$@" --global --agent zed --yes
      prune_agent_links
      link_claude_skills
      ;;
    update|upgrade)
      run_skills_cli update --global --yes "$@"
      prune_agent_links
      sync_rendered_skills
      link_claude_skills
      ;;
    *)
      warn "Unknown skills command: $sub"
      usage >&2
      exit 2
      ;;
  esac
}

