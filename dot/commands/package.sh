# dot package: install or uninstall a package and keep its list in step, so
# the two never drift apart. macOS: Homebrew and packages/bundle. --linux:
# apt and packages/apt, the exe.dev VMs' list; from the Mac that only edits the
# file, and VMs install it on their next `dot update`.

package_usage() {
  cat <<'USAGE'
Usage: dot package <command> [--linux]

  add <name> [cask]     Install, then add to packages/bundle with Homebrew's
                        description as its comment. A tapped name
                        (owner/tap/name) also adds its tap and trusted: true
  remove <name>         Remove from packages/bundle (and its tap, if nothing else
                        uses it), then ask before uninstalling. --uninstall
                        skips the question, --keep keeps it installed
  list                  Every packages/bundle entry, and whether it is installed
  check                 What packages/bundle lists but isn't installed

  --linux               Use packages/apt (Ubuntu, exe.dev VMs) instead. From the
                        Mac, add and remove only edit the file
USAGE
}

cmd_package() {
  local arg args=() linux=false
  for arg in "$@"; do
    if [[ "$arg" == --linux ]]; then linux=true; else args+=("$arg"); fi
  done
  [[ "$dot_os" == linux ]] && linux=true
  set -- ${args[@]+"${args[@]}"}
  local sub="${1:-list}"
  [[ $# -gt 0 ]] && shift
  if [[ "$linux" == true ]]; then
    case "$sub" in
      add) apt_list_add "$@" ;;
      remove|rm) apt_list_remove "$@" ;;
      list|ls) apt_list_show ;;
      check)
        [[ "$dot_os" == linux ]] || fail "Run 'dot package check' on a VM to check packages/apt."
        apt_missing
        ;;
      -h|--help|help) package_usage ;;
      *) warn "Unknown package command: $sub"; package_usage >&2; exit 2 ;;
    esac
    return
  fi
  command -v brew >/dev/null || fail "Homebrew is not installed; run: dot init --only homebrew"
  case "$sub" in
    add) package_add "$@" ;;
    remove|rm) package_remove "$@" ;;
    list|ls) package_list ;;
    check) brew bundle check --verbose --file="$brewfile" ;;
    -h|--help|help) package_usage ;;
    *) warn "Unknown package command: $sub"; package_usage >&2; exit 2 ;;
  esac
}

# packages/apt: leading comment lines, then one name per line, kept sorted.
apt_list_write() {
  local tmp
  tmp="$(mktemp)"
  { sed -n '/^#/!q;p' "$apt_list"; apt_packages | sort -u; } >"$tmp" && cat "$tmp" >"$apt_list"
  rm -f "$tmp"
}

apt_list_add() {
  [[ $# -eq 1 ]] || { package_usage >&2; exit 2; }
  local name="$1"
  if apt_packages | grep -qxF "$name"; then
    info "$name is already in packages/apt"
    return 0
  fi
  if [[ "$dot_os" == linux ]]; then
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$name" \
      || fail "apt-get install failed; packages/apt is unchanged."
  fi
  printf '%s\n' "$name" >>"$apt_list"
  apt_list_write
  info "Added $name to packages/apt"
}

apt_list_remove() {
  local name="" uninstall=ask tmp
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --uninstall) uninstall=yes ;;
      --keep) uninstall=no ;;
      -*) fail "Unknown option: $1" ;;
      *) [[ -z "$name" ]] || { package_usage >&2; exit 2; }; name="$1" ;;
    esac
    shift
  done
  [[ -n "$name" ]] || { package_usage >&2; exit 2; }
  apt_packages | grep -qxF "$name" || fail "$name is not in packages/apt (see: dot package list --linux)"
  tmp="$(mktemp)"
  grep -vxF "$name" "$apt_list" >"$tmp" && cat "$tmp" >"$apt_list"
  rm -f "$tmp"
  info "Removed $name from packages/apt"
  [[ "$dot_os" == linux ]] && apt_installed "$name" || return 0
  if [[ "$uninstall" == ask ]]; then
    confirm "Uninstall $name too?" && uninstall=yes || uninstall=no
  fi
  if [[ "$uninstall" == yes ]]; then
    sudo apt-get remove -y -qq "$name"
  else
    info "$name stays installed"
  fi
}

apt_list_show() {
  local name mark=" "
  for name in $(apt_packages); do
    if [[ "$dot_os" == linux ]]; then
      if apt_installed "$name"; then mark="${c_green}✓${c_reset}"; else mark="${c_red}✗${c_reset}"; fi
    fi
    printf '  %s apt   %s\n' "$mark" "$name"
  done
}

package_add() {
  [[ $# -ge 1 && $# -le 2 ]] || { package_usage >&2; exit 2; }
  local name="$1" kind="${2:-brew}" tap description options="" block=""
  [[ "$kind" == brew || "$kind" == cask ]] || fail "Kind must be brew or cask, not: $kind"
  tap="$(tap_of "$name")"

  if brew_installed "$kind" "$name"; then
    info "$name is already installed"
  else
    brew install --yes "--$( [[ "$kind" == cask ]] && echo cask || echo formula )" "$name" \
      || fail "brew install failed; packages/bundle is unchanged."
  fi

  if [[ -n "$(brewfile_find "$name")" ]]; then
    info "Already in packages/bundle as: $(brewfile_find "$name")"
    return 0
  fi
  if [[ -n "$tap" ]] && ! brewfile_has tap "$tap"; then
    brewfile_insert tap "$tap" "tap \"$tap\""$'\n'
    info "Added tap \"$tap\" to packages/bundle"
  fi
  # Homebrew asks before using packages from third-party taps; existing tapped
  # entries mark theirs trusted, so `brew bundle` doesn't stop to ask.
  [[ -n "$tap" ]] && options=", trusted: true"
  description="$(brew_description "$kind" "$name")"
  [[ -n "$description" ]] && block="# $description"$'\n'
  block+="$kind \"$name\"$options"$'\n'
  brewfile_insert "$kind" "$name" "$block"
  info "Added $kind \"$name\" to packages/bundle"
}

package_remove() {
  local name="" uninstall=ask found kind full tap
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --uninstall) uninstall=yes ;;
      --keep) uninstall=no ;;
      -*) fail "Unknown option: $1" ;;
      *) [[ -z "$name" ]] || { package_usage >&2; exit 2; }; name="$1" ;;
    esac
    shift
  done
  [[ -n "$name" ]] || { package_usage >&2; exit 2; }

  found="$(brewfile_find "$name")"
  [[ -n "$found" ]] || fail "$name is not in packages/bundle (see: dot package list)"
  kind="${found%% *}"
  full="${found#* }"
  brewfile_remove "$kind" "$full"
  info "Removed $kind \"$full\" from packages/bundle"

  tap="$(tap_of "$full")"
  if [[ -n "$tap" ]] && ! grep -q "\"$tap/" "$brewfile"; then
    brewfile_remove tap "$tap"
    info "Removed tap \"$tap\" (nothing else in packages/bundle uses it)"
  fi

  [[ "$kind" == npm ]] && { info "npm packages aren't uninstalled here; run: npm uninstall -g $full"; return 0; }
  brew_installed "$kind" "$full" || return 0
  if [[ "$uninstall" == ask ]]; then
    confirm "Uninstall $full too?" && uninstall=yes || uninstall=no
  fi
  if [[ "$uninstall" == yes ]]; then
    brew uninstall "--$( [[ "$kind" == cask ]] && echo cask || echo formula )" "$full"
  else
    info "$full stays installed"
  fi
}

package_list() {
  local kind name rest mark installed
  # One `brew list` per kind instead of one per package.
  installed="$(brew list --formula -1 | sed 's/^/brew /'; brew list --cask -1 | sed 's/^/cask /')"
  while read -r kind name rest; do
    name="${name#\"}"
    name="${name%%\"*}"
    case "$kind" in
      brew|cask)
        if grep -qx "$kind ${name##*/}" <<<"$installed"; then
          mark="${c_green}✓${c_reset}"
        else
          mark="${c_red}✗${c_reset}"
        fi
        ;;
      *) mark=" " ;;
    esac
    printf '  %s %-5s %s\n' "$mark" "$kind" "$name"
  done < <(grep -E '^(tap|brew|cask|npm) ' "$brewfile")
}
