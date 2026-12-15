# Linking: stow the home/ package into ~, the folded directories, agent skill
# links for Claude Code. dot update and dot sync run it after pulling.

# .stowrc sets --no-folding, so stow links file by file and a file added to the
# repo only appears after relinking. These directories (relative to the home
# package) are linked as one directory symlink instead, so new files appear
# immediately. Only list directories no app writes into, or those writes land
# in the repo.
folded_dirs=(
  .agents/skills
  .config/agent-board
  .config/zsh
)

# Paths in the home package that stay in the repo and never get a link in ~.
# Passed to stow as --ignore, which adds to stow's built-in ignore list; a
# .stow-local-ignore file would replace that list instead.
ignored_paths=(
  .gitconfig.local.sample
)

# Machine files: each machine keeps its own copy in ~, because the values differ
# per machine (repo paths, usernames, app-written state). The repo tracks only a
# seed, home/<path>.sample; `dot link` copies it to ~/<path> when that is
# missing and never touches the copy after that. Edit the copy in ~, not the
# repo. Neither the file nor its seed is linked.
machine_files=(
  .codex/config.toml
  .config/wt/config
)
for path in "${machine_files[@]}"; do
  ignored_paths+=("$path" "$path.sample")
done
unset path

# Also never linked on Linux (exe.dev VMs): files that only work on this Mac.
# gpg-agent.conf points at pinentry-mac.
if [[ "$(uname -s)" != Darwin ]]; then
  ignored_paths+=(
    .gnupg
  )
fi

# ------------------------------------------------------------------------------
# Linking: stow packages and folded directories
# ------------------------------------------------------------------------------

# A stow package is a top-level directory with tracked files, except
# dot-directories, dot/ (this CLI) and packages/ (package lists).
# Gitignored directories (local scratch) are never stowed.
packages() {
  git -C "$repo_root" ls-files | sed -n 's|^\([^./][^/]*\)/.*|\1|p' | sort -u | grep -vxE 'dot|packages'
}

# Sets stow_args for a package. Bash 3.2 (macOS) has no mapfile, so this fills
# a global array instead of printing.
set_stow_args() {
  local package="$1" dir
  # --no-folding is also in .stowrc, but stow reads that only from the current
  # directory, and dot runs from anywhere (first boot on a VM runs from ~).
  stow_args=(--dir="$repo_root" --target="$target" --no-folding)
  if [[ "$package" == home ]]; then
    for dir in "${folded_dirs[@]}" "${ignored_paths[@]}"; do
      stow_args+=("--ignore=(^|/)${dir//./\\.}")
    done
  fi
}

# Move aside real files that would block stow (e.g. a default ~/.zshrc). The sed
# patterns cover the conflict messages of stow >= 2.4, of older releases such
# as Ubuntu 24.04's 2.3.1 ("neither a link nor a directory"), and a symlink
# stow didn't make (exe.dev's ~/.claude/CLAUDE.md).
backup_conflicts() {
  local package="$1" conflict path
  set_stow_args "$package"
  while IFS= read -r conflict; do
    [[ -n "$conflict" ]] || continue
    path="$target/$conflict"
    if [[ -e "$path" || -L "$path" ]]; then
      warn "Backing up $path -> $path.pre-dotfiles"
      mv "$path" "$path.pre-dotfiles"
    fi
  done < <(stow --no --verbose "${stow_args[@]}" "$package" 2>&1 \
             | sed -n \
                 -e 's/.*over existing target \(.*\) since neither a link nor a directory.*/\1/p' \
                 -e 's/.*existing target is neither a directory nor owned by stow: //p' \
                 -e 's/.*existing target is neither a link nor a directory: //p' \
                 -e 's/.*existing target is not owned by stow: //p' \
             || true)
}

stow_package() {
  local package="$1"
  backup_conflicts "$package"
  set_stow_args "$package"
  stow --restow "${stow_args[@]}" "$package"
}

# Relative link target from $target/<dir> to the repo copy, like stow writes.
folded_link_target() {
  local dir="$1" up="" slashes
  # One "../" per slash climbs from the link's parent directory back to $target.
  slashes="${dir//[^\/]/}"
  while [[ ${#up} -lt $((${#slashes} * 3)) ]]; do up+="../"; done
  if [[ "$repo_root" == "$target"/* ]]; then
    printf '%s%s/home/%s\n' "$up" "${repo_root#"$target"/}" "$dir"
  else
    printf '%s/home/%s\n' "$repo_root" "$dir"
  fi
}

# True when $1 holds nothing but symlinks into the repo and empty directories,
# i.e. leftovers from file-by-file linking that are safe to replace.
only_repo_links() {
  local entry
  while IFS= read -r -d '' entry; do
    if [[ -L "$entry" ]]; then
      [[ "$(readlink "$entry")" == *"${repo_root##*/}/"* ]] || return 1
    elif [[ ! -d "$entry" ]]; then
      return 1
    fi
  done < <(find "$1" -mindepth 1 -print0)
}

link_folded_dir() {
  local dir="$1"
  local link="$target/$dir"
  local expected
  expected="$(folded_link_target "$dir")"

  [[ -d "$repo_root/home/$dir" ]] || return 0
  if [[ -L "$link" ]]; then
    [[ "$(readlink "$link")" == "$expected" ]] && return 0
    rm "$link"
  elif [[ -d "$link" ]]; then
    if ! only_repo_links "$link"; then
      warn "Refusing to replace $link: it holds files that aren't links into the repo"
      return 1
    fi
    rm -r "$link"
  elif [[ -e "$link" ]]; then
    warn "Refusing to replace non-directory $link"
    return 1
  fi
  mkdir -p "$(dirname "$link")"
  ln -s "$expected" "$link"
  info "Linked $link -> $expected"
}

# Give each machine file a real copy in ~. A link into the repo (from before
# the file became per machine) becomes a copy of what it points at, so nothing
# is lost; a missing file, or a link the repo no longer backs, gets the seed.
seed_machine_files() {
  local path dest seed
  for path in "${machine_files[@]}"; do
    dest="$target/$path"
    seed="$managed_home/$path.sample"
    if [[ -L "$dest" && "$(readlink "$dest")" == *"${repo_root##*/}/"* ]]; then
      if [[ -f "$dest" ]]; then
        cp "$dest" "$dest.tmp" && rm "$dest" && mv "$dest.tmp" "$dest" || return 1
        info "Made $dest this machine's own copy (edit it there)"
        continue
      fi
      rm "$dest"
    fi
    [[ -e "$dest" || -L "$dest" || ! -f "$seed" ]] && continue
    mkdir -p "$(dirname "$dest")"
    cp "$seed" "$dest" || return 1
    info "Seeded $dest from home/$path.sample; edit it for this machine"
  done
}

# Machine files that are missing in ~ or still links into the repo.
machine_file_changes() {
  local path dest
  for path in "${machine_files[@]}"; do
    dest="$target/$path"
    if [[ -L "$dest" || ! -e "$dest" ]] && [[ -f "$managed_home/$path.sample" ]]; then
      printf '%s\n' "$dest"
    fi
  done
  return 0
}

# Links in ~ for ignored_paths, left over from before they were ignored.
ignored_links() {
  local path link
  for path in "${ignored_paths[@]}"; do
    link="$target/$path"
    if [[ -L "$link" && "$(readlink "$link")" == *"${repo_root##*/}/"* ]]; then
      printf '%s\n' "$link"
    fi
  done
}

# Links into the repo whose file was deleted or moved. Stow leaves these behind.
dangling_links() {
  local package entry
  for package in $(packages); do
    for entry in "$repo_root/$package"/* "$repo_root/$package"/.[!.]*; do
      [[ -e "$entry" || -L "$entry" ]] || continue
      entry="$target/${entry##*/}"
      [[ -e "$entry" || -L "$entry" ]] || continue
      find "$entry" -type l ! -exec test -e {} \; -print 2>/dev/null || true
    done
  done | while IFS= read -r entry; do
    if [[ "$(readlink "$entry")" == *"${repo_root##*/}/"* ]]; then
      printf '%s\n' "$entry"
    fi
  done
}

# ------------------------------------------------------------------------------
# Linking: agent skills
# ------------------------------------------------------------------------------

# Canonical multi-target skill templates live under .skills/<name>/. They use
# HTML comment blocks (`<!-- if:local -->`, `<!-- if:devin -->`, `<!-- else -->`,
# `<!-- endif -->`) and render into both home/.agents/skills/<name> (target: local)
# and .plugins/devin/skills/<name> (target: devin).
render_skill_file() {
  local src="$1" dst="$2" target_name="$3" rel="$4"
  local notice

  case "$src" in
    *.md)
      notice="<!-- Generated by 'dot skills sync' from .skills/${rel} (target: ${target_name}). Edit the template, not this file. -->"
      awk -v target="$target_name" -v notice="$notice" '
        BEGIN {
          in_if = 0; branch = 0; seen_else = 0; emit = 1;
          fm_state = 0; notice_done = 0;
        }
        {
          line = $0
          trimmed = line
          gsub(/^[[:space:]]+|[[:space:]]+$/, "", trimmed)

          if (trimmed ~ /^<!--[[:space:]]*if:(local|devin)[[:space:]]*-->$/) {
            if (in_if) {
              print "nested <!-- if:... --> at line " NR > "/dev/stderr"
              exit 2
            }
            cond = trimmed
            sub(/^<!--[[:space:]]*if:/, "", cond)
            sub(/[[:space:]]*-->$/, "", cond)
            in_if = 1
            seen_else = 0
            emit = (cond == target) ? 1 : 0
            next
          }
          if (trimmed ~ /^<!--[[:space:]]*if:[^[:space:]]+[[:space:]]*-->$/) {
            print "unknown conditional target at line " NR ": " trimmed > "/dev/stderr"
            exit 2
          }
          if (trimmed ~ /^<!--[[:space:]]*else[[:space:]]*-->$/) {
            if (!in_if || seen_else) {
              print "unexpected <!-- else --> at line " NR > "/dev/stderr"
              exit 2
            }
            seen_else = 1
            emit = emit ? 0 : 1
            next
          }
          if (trimmed ~ /^<!--[[:space:]]*endif[[:space:]]*-->$/) {
            if (!in_if) {
              print "unexpected <!-- endif --> at line " NR > "/dev/stderr"
              exit 2
            }
            in_if = 0
            seen_else = 0
            emit = 1
            next
          }

          if (!emit) next

          if (NR == 1 && line == "---") {
            fm_state = 1
            print line
            next
          }
          if (fm_state == 1) {
            print line
            if (line == "---") {
              fm_state = 2
              print notice
              notice_done = 1
            }
            next
          }
          if (!notice_done) {
            print notice
            notice_done = 1
          }
          print line
        }
        END {
          if (in_if) {
            print "unclosed <!-- if:... --> directive" > "/dev/stderr"
            exit 2
          }
        }
      ' "$src" >"$dst"
      ;;
    *)
      cp -p "$src" "$dst"
      ;;
  esac
}

# Upstream vendor skills installed in home/.agents/skills/ (managed by
# `dot skills add|update`) that are mirrored into .plugins/devin/skills/ by
# `dot skills sync` so Devin Cloud sessions can invoke them as sibling skills.
devin_shared_skills=(
  api-design
  benchmark-checklist
  blast-radius
  codebase-design
  domain-modeling
  first-principles
  typescript-best-practices
  unslop
)

# Devin-only plugin skills that intentionally live under .plugins/devin/skills/
# without being linked back into home/.agents/skills/ (in addition to bot-*).
devin_only_skills=(
  no-comments
)

in_skill_list() {
  local needle="$1" item
  shift
  for item in "$@"; do
    [[ "$item" == "$needle" ]] && return 0
  done
  return 1
}

# Mirror curated vendor skills from home/.agents/skills/<name> into
# .plugins/devin/skills/<name> so the Devin plugin is self-contained.
# With --check, reports drift and exits 1 without modifying files.
sync_devin_shared_skills() {
  local check=false
  [[ "${1:-}" == "--check" ]] && check=true

  local src_root="$managed_home/.agents/skills"
  local dest_root="$repo_root/.plugins/devin/skills"
  local name src_dir dest_dir shared_tmp stage file rel out_file existing_file
  local dirty=false rc=0

  shared_tmp="$(mktemp -d)"

  for name in ${devin_shared_skills[@]+"${devin_shared_skills[@]}"}; do
    src_dir="$src_root/$name"
    dest_dir="$dest_root/$name"
    if [[ ! -d "$src_dir" ]]; then
      warn "Shared Devin skill missing from $src_dir"
      rm -rf "$shared_tmp"
      return 1
    fi

    stage="$shared_tmp/$name"
    mkdir -p "$stage"
    while IFS= read -r file; do
      [[ -n "$file" ]] || continue
      rel="${file#"$src_dir"/}"
      out_file="$stage/$rel"
      mkdir -p "$(dirname "$out_file")"
      cp -p "$file" "$out_file"
    done < <(find "$src_dir" -type f ! -name '.DS_Store' | sort)

    if [[ "$check" == true ]]; then
      if [[ -L "$dest_dir" || ! -d "$dest_dir" ]]; then
        printf '%s (devin-shared): missing or symlink\n' "$dest_dir"
        dirty=true
        continue
      fi
      if ! diff -ruN "$dest_dir" "$stage" >/dev/null 2>&1; then
        printf '%s (devin-shared): out of date with %s\n' "$dest_dir" "$src_dir"
        dirty=true
      fi
      continue
    fi

    mkdir -p "$dest_root"
    [[ -L "$dest_dir" ]] && rm "$dest_dir"
    mkdir -p "$dest_dir"

    while IFS= read -r file; do
      [[ -n "$file" ]] || continue
      rel="${file#"$stage"/}"
      out_file="$dest_dir/$rel"
      mkdir -p "$(dirname "$out_file")"
      if [[ ! -f "$out_file" ]] || ! cmp -s "$file" "$out_file"; then
        cp -p "$file" "$out_file"
        info "Synced devin shared skill: $name/$rel"
      fi
    done < <(find "$stage" -type f | sort)

    while IFS= read -r existing_file; do
      [[ -n "$existing_file" ]] || continue
      rel="${existing_file#"$dest_dir"/}"
      if [[ ! -f "$stage/$rel" ]]; then
        rm "$existing_file"
        info "Removed stale devin shared skill file: $name/$rel"
      fi
    done < <(find "$dest_dir" -type f | sort)
  done

  rm -rf "$shared_tmp"
  if [[ "$check" == true && "$dirty" == true ]]; then
    rc=1
  fi
  return "$rc"
}

# Render all template skills under .skills/<name>/ to local and devin targets,
# and mirror devin_shared_skills into .plugins/devin/skills/.
# With --check, reports drift and exits 1 without modifying files.
sync_rendered_skills() {
  local check=false
  [[ "${1:-}" == "--check" ]] && check=true

  local templates_dir="$repo_root/.skills"
  [[ -d "$templates_dir" ]] || return 0

  local tmp_root src_dir name target_name dest_root dest_dir file rel out_file existing_file
  local dirty=false rc=0
  tmp_root="$(mktemp -d)"
  trap 'rm -rf "$tmp_root"; trap - RETURN' RETURN

  for src_dir in "$templates_dir"/*; do
    [[ -d "$src_dir" && ! -L "$src_dir" ]] || continue
    name="${src_dir##*/}"

    for target_name in local devin; do
      if [[ "$target_name" == "local" ]]; then
        dest_root="$managed_home/.agents/skills"
      else
        dest_root="$repo_root/.plugins/devin/skills"
      fi
      dest_dir="$dest_root/$name"
      local stage="$tmp_root/$target_name/$name"
      mkdir -p "$stage"

      while IFS= read -r file; do
        [[ -n "$file" ]] || continue
        rel="${file#"$src_dir"/}"
        out_file="$stage/$rel"
        mkdir -p "$(dirname "$out_file")"
        if ! render_skill_file "$file" "$out_file" "$target_name" "$name/$rel"; then
          warn "Failed to render .skills/$name/$rel for target $target_name"
          return 1
        fi
      done < <(find "$src_dir" -type f ! -name '.DS_Store' | sort)

      if [[ "$check" == true ]]; then
        if [[ -L "$dest_dir" || ! -d "$dest_dir" ]]; then
          printf '%s (%s): missing or still a symlink\n' "$dest_dir" "$target_name"
          dirty=true
          continue
        fi
        if ! diff -ruN "$dest_dir" "$stage" >/dev/null 2>&1; then
          printf '%s (%s): out of date with .skills/%s\n' "$dest_dir" "$target_name" "$name"
          dirty=true
        fi
        continue
      fi

      mkdir -p "$dest_root"
      if [[ -L "$dest_dir" ]]; then
        rm "$dest_dir"
      fi
      mkdir -p "$dest_dir"

      # Write new or changed files.
      while IFS= read -r file; do
        [[ -n "$file" ]] || continue
        rel="${file#"$stage"/}"
        out_file="$dest_dir/$rel"
        mkdir -p "$(dirname "$out_file")"
        if [[ ! -f "$out_file" ]] || ! cmp -s "$file" "$out_file"; then
          cp -p "$file" "$out_file"
          info "Rendered $target_name skill: $name/$rel"
        fi
      done < <(find "$stage" -type f | sort)

      # Remove stale files no longer in the template.
      while IFS= read -r existing_file; do
        [[ -n "$existing_file" ]] || continue
        rel="${existing_file#"$dest_dir"/}"
        if [[ ! -f "$stage/$rel" ]]; then
          rm "$existing_file"
          info "Removed stale $target_name skill file: $name/$rel"
        fi
      done < <(find "$dest_dir" -type f | sort)
    done
  done

  if [[ "$check" == true ]]; then
    if ! sync_devin_shared_skills --check; then
      dirty=true
    fi
  else
    sync_devin_shared_skills || return 1
  fi

  if [[ "$check" == true && "$dirty" == true ]]; then
    rc=1
  fi
  return "$rc"
}

# Plugins under .plugins/<plugin>/skills own their skill files so each plugin
# is self-contained when cloned on its own. Link them back into
# home/.agents/skills so every agent sees them like any other skill, skipping
# template-rendered skills managed by sync_rendered_skills (.skills/<name>/).
link_plugin_skills() {
  local agents_dir="$managed_home/.agents/skills"
  local source plugin name link expected current

  mkdir -p "$agents_dir"

  for source in "$repo_root"/.plugins/*/skills/*; do
    [[ -d "$source" && ! -L "$source" ]] || continue
    name="${source##*/}"
    [[ -d "$repo_root/.skills/$name" ]] && continue
    [[ "$name" == bot-* ]] && continue
    in_skill_list "$name" ${devin_shared_skills[@]+"${devin_shared_skills[@]}"} && continue
    in_skill_list "$name" ${devin_only_skills[@]+"${devin_only_skills[@]}"} && continue
    plugin="${source%/skills/*}"
    plugin="${plugin##*/}"
    link="$agents_dir/$name"
    expected="../../../.plugins/$plugin/skills/$name"

    if [[ -L "$link" ]]; then
      current="$(readlink "$link")"
      [[ "$current" == "$expected" ]] && continue
      info "Updating $link -> $expected"
      ln -sfn "$expected" "$link"
    elif [[ -e "$link" ]]; then
      warn "Refusing to replace non-symlink: $link (also in .plugins/$plugin)"
      return 1
    else
      info "Linking $link -> $expected"
      ln -s "$expected" "$link"
    fi
  done

  # Remove links into .plugins whose skill was deleted or moved.
  for link in "$agents_dir"/*; do
    [[ -L "$link" && ! -e "$link" ]] || continue
    case "$(readlink "$link")" in
      ../../../.plugins/*)
        info "Removing stale link $link"
        rm "$link"
        ;;
    esac
  done
}

# Codex and Pi read ~/.agents/skills directly; only Claude Code needs one link
# per skill in ~/.claude/skills (not in this repo, since Claude Code writes its
# own files there). A real folder Claude Code created is never replaced.
link_claude_skills() {
  local target_dir="$target/.claude/skills"
  local source name link expected rc=0

  mkdir -p "$target_dir"

  for source in "$managed_home/.agents/skills"/*; do
    [[ -d "$source" ]] || continue
    name="${source##*/}"
    link="$target_dir/$name"
    expected="../../.agents/skills/$name"

    if [[ -L "$link" ]]; then
      [[ "$(readlink "$link")" == "$expected" ]] && continue
      info "Updating $link -> $expected"
      ln -sfn "$expected" "$link"
    elif [[ -e "$link" ]]; then
      warn "Refusing to replace non-symlink: $link"
      rc=1
    else
      info "Linking $link -> $expected"
      ln -s "$expected" "$link"
    fi
  done

  # Remove links made here whose skill is gone.
  for link in "$target_dir"/*; do
    [[ -L "$link" ]] || continue
    name="${link##*/}"
    if [[ "$(readlink "$link")" == "../../.agents/skills/$name" && ! -e "$managed_home/.agents/skills/$name" ]]; then
      info "Removing stale link $link"
      rm "$link"
    fi
  done
  return "$rc"
}

# Skills with no link, or a stale one, in ~/.claude/skills.
claude_skill_changes() {
  local source name link
  for source in "$managed_home/.agents/skills"/*; do
    [[ -d "$source" ]] || continue
    name="${source##*/}"
    link="$target/.claude/skills/$name"
    [[ -L "$link" && "$(readlink "$link")" == "../../.agents/skills/$name" ]] || printf '%s\n' "$link"
  done
  for link in "$target/.claude/skills"/*; do
    [[ -L "$link" && ! -e "$link" ]] && printf '%s\n' "$link"
  done
  return 0
}

# shellcheck disable=SC2016  # written literally; matched in ~/.bashrc
old_env_line='[ -r "$HOME/.config/env/load.sh" ] && . "$HOME/.config/env/load.sh"  # machine env (dot)'
# shellcheck disable=SC2016
old_board_line='[ -r "$HOME/.config/board.sh" ] && . "$HOME/.config/board.sh"  # board client (dot)'

# Drop a line from a file, if it is there.
drop_line() {
  grep -qxF "$1" "$2" 2>/dev/null || return 0
  grep -vxF "$1" "$2" >"$2.tmp" && mv "$2.tmp" "$2"
}

# Linux only (exe.dev VMs): remove the skills-sync link from before dot took
# over, and the lines that once loaded the board client and the machine
# environment (~/.config/env, gone: agent-board keeps its settings in its own
# config.toml).
link_linux_extras() {
  [[ -L "$target/.local/bin/skills-sync" ]] && rm "$target/.local/bin/skills-sync"
  drop_line "$old_board_line" "$target/.bashrc"
  drop_line "$old_board_line" "$target/.profile"
  drop_line "$old_env_line" "$target/.bashrc"
  return 0
}

link_all() {
  local package dir entry rc=0
  # Before stow and the stale-link cleanup, which would drop a machine file's
  # old link into the repo.
  seed_machine_files || rc=1
  for package in $(packages); do
    if stow_package "$package"; then
      info "Stowed $package"
    else
      warn "Could not stow $package (see above)"
      rc=1
    fi
  done
  # A refused folder doesn't stop the rest; link exits 1 at the end instead.
  for dir in "${folded_dirs[@]}"; do
    link_folded_dir "$dir" || rc=1
  done
  while IFS= read -r entry; do
    rm "$entry"
    info "Removed dangling link $entry"
  done < <(dangling_links)
  while IFS= read -r entry; do
    rm "$entry"
    info "Removed link to ignored path $entry"
  done < <(ignored_links)
  sync_rendered_skills || rc=1
  link_plugin_skills || rc=1
  link_claude_skills || rc=1
  [[ "$(uname -s)" == Darwin ]] || link_linux_extras
  return "$rc"
}

link_status() {
  local package dir link out clean=true
  for package in $(packages); do
    set_stow_args "$package"
    out="$(stow --no --verbose "${stow_args[@]}" "$package" 2>&1 | grep -v 'simulation mode' || true)"
    if [[ -n "$out" ]]; then
      clean=false
      printf '%s: pending stow changes\n%s\n' "$package" "$out"
    fi
  done
  for dir in "${folded_dirs[@]}"; do
    link="$target/$dir"
    if [[ ! -L "$link" || "$(readlink "$link")" != "$(folded_link_target "$dir")" ]]; then
      clean=false
      printf '%s: not linked as a directory\n' "$link"
    fi
  done
  out="$(dangling_links)"
  if [[ -n "$out" ]]; then
    clean=false
    printf 'Dangling links:\n%s\n' "$out"
  fi
  out="$(ignored_links)"
  if [[ -n "$out" ]]; then
    clean=false
    printf 'Links to ignored paths:\n%s\n' "$out"
  fi
  out="$(machine_file_changes)"
  if [[ -n "$out" ]]; then
    clean=false
    printf 'Machine files to seed or copy (home/<path>.sample):\n%s\n' "$out"
  fi
  out="$(sync_rendered_skills --check || true)"
  if [[ -n "$out" ]]; then
    clean=false
    printf 'Template skills out of sync (run "dot skills sync"):\n%s\n' "$out"
  fi
  out="$(claude_skill_changes)"
  if [[ -n "$out" ]]; then
    clean=false
    printf 'Claude Code skill links missing or stale:\n%s\n' "$out"
  fi
  info "Linked as whole directories: ${folded_dirs[*]/#/~/}"
  info "Never linked: ${ignored_paths[*]}"
  info "Machine files (own copy per machine): ${machine_files[*]/#/~/}"
  if [[ "$clean" == true ]]; then
    info "All packages linked."
  else
    info "Run 'dot link' to fix."
    return 1
  fi
}

