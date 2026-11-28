# mise owns Node and the global npm CLIs (pi, vercel, agent-browser, ...) in
# home/.config/mise/config.toml. It runs after links, so that config is in
# place. mise waits 24h before installing a new release (minimum_release_age),
# so `dot update` can lag a fresh release by a day.
#
# macOS gets mise from packages/bundle. Linux (exe.dev VMs) has no Ubuntu
# package for it, so this installs it with mise's own installer into
# ~/.local/bin, and puts its shims on PATH in ~/.profile so login shells and
# the agents they start find node and the npm CLIs.
define_component mise all optional "mise tools (Node, npm CLIs)"

# shellcheck disable=SC2016  # written literally; expands in ~/.profile
mise_profile_line='export PATH="$HOME/.local/share/mise/shims:$PATH"  # mise tools (dot)'

mise_nothing_missing() {
  [[ -z "$(mise ls --missing 2>/dev/null)" ]]
}

mise_on_profile() {
  grep -qxF "$mise_profile_line" "$HOME/.profile" 2>/dev/null
}

# Linux: install mise if it's missing, and add its shims to ~/.profile.
mise_setup_linux() {
  [[ "$dot_os" == linux ]] || return 0
  export PATH="$HOME/.local/bin:$PATH"
  if ! command -v mise >/dev/null; then
    info "Installing mise (https://mise.run)..."
    curl -fsSL https://mise.run | sh || { mark_fail "mise install failed"; return 1; }
  fi
  mise_on_profile || printf '\n%s\n' "$mise_profile_line" >>"$HOME/.profile"
}

mise_missing_hint() {
  if [[ "$dot_os" == linux ]]; then echo "dot init --only mise"; else echo "brew \"mise\" in packages/bundle"; fi
}

component_mise_install() {
  mise_setup_linux || return 1
  command -v mise >/dev/null || { mark_fail "mise is missing ($(mise_missing_hint))"; return 1; }
  mise install --yes || { mark_fail "mise install failed"; return 1; }
  mark_ok "mise tools are installed"
}

component_mise_update() {
  mise_setup_linux || return 1
  command -v mise >/dev/null || { mark_fail "mise is missing ($(mise_missing_hint))"; return 1; }
  [[ "$dot_os" == linux ]] && { mise self-update --yes >/dev/null 2>&1 || mark_warn "mise self-update failed"; }
  mise upgrade --yes || { mark_fail "mise upgrade failed"; return 1; }
  mark_ok "mise tools are up to date"
  # pi's own packages (home/.pi/agent/settings.json); mise upgrades pi itself.
  # --no-approve: ignore project-local pi files in whatever directory this runs from.
  if mise which pi >/dev/null 2>&1; then
    mise exec -- pi update --extensions --no-approve || { mark_warn "pi update --extensions failed"; return 0; }
    mark_ok "pi packages are up to date"
  fi
}

component_mise_check() {
  local rc=0
  [[ "$dot_os" == linux ]] && export PATH="$HOME/.local/bin:$PATH"
  check_item --hint "$(mise_missing_hint)" "mise is installed" command -v mise || rc=1
  check_item --warn --hint "dot init --only mise" "Every tool in the mise config is installed" mise_nothing_missing
  if [[ "$dot_os" == linux ]]; then
    check_item --warn --hint "dot init --only mise" ".profile puts mise's shims on PATH" mise_on_profile
  fi
  return "$rc"
}
