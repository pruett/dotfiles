# Antigravity CLI (agy) on Linux (exe.dev VMs). The Mac gets it from
# packages/bundle (cask "antigravity-cli"); there is no apt package. This does
# what Google's installer (https://antigravity.google/cli/install.sh) does:
# read the release manifest, download, check the sha512, keep the binary.
# It doesn't run that installer: it skips an existing ~/.local/bin/agy (our
# wrapper, home/.local/bin/agy) and then edits shell profiles.
#
# The binary goes in ~/.local/share/agy/agy, where the wrapper finds it; it
# updates itself in the background, so `dot update` only installs a missing one.
# Signing in is by hand, once per VM: run `agy`.
define_component agy linux optional "Antigravity CLI (agy)"

agy_manifest_base="https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests"
agy_bin="$HOME/.local/share/agy/agy"

agy_platform() {
  local arch
  case "$(uname -m)" in
    x86_64 | amd64) arch=amd64 ;;
    arm64 | aarch64) arch=arm64 ;;
    *) return 1 ;;
  esac
  if ldd /bin/ls 2>&1 | grep -q musl; then
    echo "linux_${arch}_musl"
  else
    echo "linux_${arch}"
  fi
}

agy_json_value() {
  sed -n 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' <<<"$1"
}

agy_install_binary() {
  local platform manifest version url sha512 work status=1
  platform="$(agy_platform)" || { mark_fail "agy: unsupported CPU $(uname -m)"; return 1; }
  manifest="$(curl -fsSL --retry 3 "$agy_manifest_base/$platform.json")" \
    || { mark_fail "Could not read the agy release manifest"; return 1; }
  version="$(agy_json_value "$manifest" version)"
  url="$(agy_json_value "$manifest" url)"
  sha512="$(agy_json_value "$manifest" sha512)"
  [[ -n "$url" && -n "$sha512" ]] || { mark_fail "The agy release manifest has no url or sha512"; return 1; }

  work="$(mktemp -d)" || return 1
  info "Downloading agy $version..."
  if ! curl -fsSL --retry 3 -o "$work/payload" "$url"; then
    mark_fail "Could not download agy $version"
  elif [[ "$(sha512sum "$work/payload" | cut -d' ' -f1)" != "$sha512" ]]; then
    mark_fail "The agy download failed its sha512 check; not installing it"
  else
    if [[ "$url" == *.tar.gz* ]]; then
      tar -xzf "$work/payload" -C "$work" antigravity && mv "$work/antigravity" "$work/payload"
    fi
    mkdir -p "${agy_bin%/*}" && install -m 755 "$work/payload" "$agy_bin" && status=0
    if [[ "$status" == 0 ]]; then
      mark_ok "Installed agy $version"
    else
      mark_fail "Could not install agy to $agy_bin"
    fi
  fi
  rm -rf "$work"
  return "$status"
}

component_agy_install() {
  if [[ -x "$agy_bin" ]]; then
    mark_ok "agy is installed"
  else
    agy_install_binary
  fi
}

component_agy_update() { component_agy_install; }

component_agy_check() {
  check_item --warn --hint "dot init --only agy" "agy is installed" test -x "$agy_bin"
}
