# This OS's package list: packages/bundle (Homebrew) on macOS, packages/apt on
# Linux (exe.dev VMs, Ubuntu). Edit packages/bundle with `brew bundle add|remove`, packages/apt by hand.
# gh and stow are checked separately because the components after this one
# need them.
define_component packages all required "Packages (packages/bundle or packages/apt)"

# Homebrew's ask mode stops for [y/N] before downloading. brew upgrade takes
# --yes; brew bundle has no flag, so it gets HOMEBREW_NO_ASK.

# The names in packages/apt, without comments or blank lines.
apt_packages() {
  sed -e 's/#.*//' -e 's/[[:space:]]//g' "$apt_list" | grep -v '^$'
}

apt_installed() {
  [[ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" == "install ok installed" ]]
}

apt_missing() {
  local name
  for name in $(apt_packages); do
    apt_installed "$name" || printf '%s\n' "$name"
  done
}

# Install what packages/apt lists; with --upgrade, also upgrade those packages.
apt_install() {
  local names
  # shellcheck disable=SC2046  # one word per package name
  set -- $(apt_packages)
  sudo apt-get update -qq || { mark_fail "apt-get update failed"; return 1; }
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$@" \
    || { mark_fail "apt-get install failed (see above)"; return 1; }
  names="$(apt_missing)"
  [[ -z "$names" ]] || { mark_warn "Still missing: $names"; return 0; }
  mark_ok "$# packages from packages/apt are installed"
}

packages_need_tools() {
  local tool rc=0
  for tool in gh stow; do
    check_item --hint "dot init --only packages" "$tool is installed" command -v "$tool" || rc=1
  done
  return "$rc"
}

component_packages_install() {
  if [[ "$dot_os" == linux ]]; then
    apt_install || return 1
  elif ! HOMEBREW_NO_ASK=1 brew bundle install --no-upgrade --file="$brewfile"; then
    mark_warn "Some packages/bundle entries failed (see above). 'brew bundle check --verbose' lists them; 'dot init --only packages' retries"
  fi
  packages_need_tools
}

# macOS: install anything packages/bundle lists that is missing, upgrade every
# installed formula and cask (listed or not), then delete old versions.
# Linux: install and upgrade what packages/apt lists.
component_packages_update() {
  if [[ "$dot_os" == linux ]]; then
    apt_install || return 1
    # shellcheck disable=SC2046  # one word per package name
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --only-upgrade $(apt_packages) \
      || mark_warn "apt-get upgrade failed for some packages (see above)"
    packages_need_tools
    return
  fi
  if ! HOMEBREW_NO_ASK=1 brew bundle install --no-upgrade --file="$brewfile"; then
    mark_warn "Some packages/bundle entries failed to install (see above)"
  fi
  brew upgrade --yes || mark_warn "brew upgrade failed for some packages (see above)"
  brew cleanup || mark_warn "brew cleanup failed (see above)"
  packages_need_tools
}

component_packages_check() {
  local rc=0
  packages_need_tools || rc=1
  if [[ "$dot_os" == linux ]]; then
    check_item --warn --hint "dot init --only packages" "Everything in packages/apt is installed" \
      test -z "$(apt_missing)"
  else
    check_item --warn --hint "brew bundle check --verbose" "Everything in packages/bundle is installed" \
      brew bundle check --file="$brewfile"
  fi
  return "$rc"
}
