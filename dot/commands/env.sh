# dot env: the machine environment (home/.config/env/env.tpl) on this Mac and
# the exe.dev boxes. Secrets live in 1Password; only this Mac reads them, and
# boxes get the filled-in file over ssh, so they never need 1Password.

env_template="$managed_home/.config/env/env.tpl"
env_file="$XDG_CONFIG_HOME/env/env"
env_account="my.1password.com"

# Fill in env.tpl's 1Password references and write ~/.config/env/env (600).
env_write() {
  command -v op >/dev/null ||
    fail "dot env needs 1Password's op (cask \"1password-cli\"). On an exe.dev box, run 'dot env --boxes' on the Mac instead."
  mkdir -p "$(dirname "$env_file")"
  ( umask 077 && op inject --account "$env_account" --in-file "$env_template" >"$env_file.tmp" ) ||
    { rm -f "$env_file.tmp"; fail "op inject failed; is the 1Password app unlocked?"; }
  mv "$env_file.tmp" "$env_file"
  info "Wrote $env_file: $(grep -oE '^[A-Za-z_][A-Za-z0-9_]*=' "$env_file" | tr -d = | tr '\n' ' ')"
}

# Copy ~/.config/env/env to every exe.dev box.
env_boxes() {
  local box found=false
  for box in $(exe_boxes); do
    found=true
    # shellcheck disable=SC2088 # ~ expands on the box
    if ssh -o ConnectTimeout=15 "$box" 'umask 077 && mkdir -p ~/.config/env && cat >~/.config/env/env.tmp && mv ~/.config/env/env.tmp ~/.config/env/env' <"$env_file"; then
      info "Copied to ${box}"
    else
      warn "${box}: copy failed"
    fi
  done
  $found || warn "No exe.dev boxes in 'hc machine ls'."
}

cmd_env() {
  case "${1:-}" in
    "") env_write ;;
    --boxes) env_write; env_boxes ;;
    *) fail "Usage: dot env [--boxes]" ;;
  esac
  info "Open a new shell to load it."
}
