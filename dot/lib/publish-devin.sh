# Publish .plugins/devin to SuppleCo/ai-tools (plugins/pruett) via PR,
# and pull back Devin-authored PRs merged there.
#
# Runs on stock macOS /bin/bash 3.2 and Linux bash (GitHub Actions).

devin_publish_repo="${DEVIN_PUBLISH_REPO:-SuppleCo/ai-tools}"
devin_publish_base="${DEVIN_PUBLISH_BASE:-main}"
devin_publish_path="${DEVIN_PUBLISH_PATH:-plugins/pruett}"
devin_publish_name="${DEVIN_PUBLISH_NAME:-pruett}"
devin_publish_branch="${DEVIN_PUBLISH_BRANCH:-sync/dotfiles-pruett}"
devin_publish_sync_file=".dotfiles-sync.json"

file_sha256() {
  local file="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print $1}'
  else
    fail "Need sha256sum or shasum to hash plugin files"
  fi
}

# Build the staged target plugin directory from $repo_root/.plugins/devin,
# rewriting .devin-plugin/plugin.json for the downstream plugin name/repo.
stage_devin_publish_tree() {
  local src_dir="$1" stage_dir="$2" target_repo="$3" target_base="$4" target_path="$5" plugin_name="$6"
  local file rel out_file manifest_src manifest_dst

  mkdir -p "$stage_dir"
  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$src_dir"/}"
    out_file="$stage_dir/$rel"
    mkdir -p "$(dirname "$out_file")"
    cp -p "$file" "$out_file"
  done < <(find "$src_dir" -type f ! -name '.DS_Store' | sort)

  manifest_src="$src_dir/.devin-plugin/plugin.json"
  manifest_dst="$stage_dir/.devin-plugin/plugin.json"
  [[ -f "$manifest_src" ]] || fail "Missing plugin manifest: $manifest_src"

  jq \
    --arg name "$plugin_name" \
    --arg repo "https://github.com/$target_repo" \
    --arg home "https://github.com/$target_repo/tree/$target_base/$target_path" \
    '.name = $name
     | .description = "Kevin Pruett Devin plugin (synced from pruett/dotfiles): SDLC phase skills, 3-bot manuals (Federer/Alcaraz/Djokovic), and curated engineering sub-skills"
     | .homepage = $home
     | .repository = $repo' \
    "$manifest_src" >"$manifest_dst"
}

# Write .dotfiles-sync.json recording the source commit and SHA-256 of every
# synced file in $plugin_dir (excluding the sync manifest itself).
write_devin_sync_manifest() {
  local plugin_dir="$1" source_commit="$2" out_file="$3"
  local entries_tmp file rel hash

  entries_tmp="$(mktemp)"
  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$plugin_dir"/}"
    [[ "$rel" == "$devin_publish_sync_file" ]] && continue
    hash="$(file_sha256 "$file")"
    printf '%s\t%s\n' "$rel" "$hash" >>"$entries_tmp"
  done < <(find "$plugin_dir" -type f ! -name '.DS_Store' | sort)

  jq -Rn \
    --arg sourceRepo "pruett/dotfiles" \
    --arg sourcePath ".plugins/devin" \
    --arg sourceCommit "$source_commit" \
    'reduce inputs as $line ({}; ($line | split("\t")) as $p | if ($p | length) == 2 then .[$p[0]] = $p[1] else . end)
     | {
         sourceRepo: $sourceRepo,
         sourcePath: $sourcePath,
         sourceCommit: $sourceCommit,
         files: .
       }' <"$entries_tmp" >"$out_file"
  rm -f "$entries_tmp"
}

# Clone $target_repo at $target_base into $clone_dir.
# Uses GH_TOKEN over HTTPS when set (CI), otherwise gh repo clone (local SSH/HTTPS).
# Full history: the last sync commit is the merge base for 3-way backports.
clone_devin_target_repo() {
  local target_repo="$1" target_base="$2" clone_dir="$3"
  if [[ -n "${GH_TOKEN:-}" ]]; then
    git clone --quiet --branch "$target_base" \
      "https://x-access-token:${GH_TOKEN}@github.com/${target_repo}.git" "$clone_dir"
  else
    command -v gh >/dev/null 2>&1 || fail "gh CLI is required (or set GH_TOKEN)"
    gh repo clone "$target_repo" "$clone_dir" -- --quiet --branch "$target_base"
  fi
}

# Inspect $plugin_dir against its .dotfiles-sync.json and emit tab-separated
# lines: <status>\t<relpath>, where status is modified|added|deleted|untracked.
detect_devin_downstream_drift() {
  local plugin_dir="$1"
  local sync_json="$plugin_dir/$devin_publish_sync_file"
  local rel expected actual file

  [[ -d "$plugin_dir" ]] || return 0
  if [[ ! -f "$sync_json" ]]; then
    if find "$plugin_dir" -type f ! -name '.DS_Store' | grep -q .; then
      printf 'untracked\t%s\n' "(missing $devin_publish_sync_file)"
    fi
    return 0
  fi

  # Check every file recorded in the last sync manifest.
  while IFS=$'\t' read -r rel expected; do
    [[ -n "$rel" ]] || continue
    if [[ ! -f "$plugin_dir/$rel" ]]; then
      printf 'deleted\t%s\n' "$rel"
    else
      actual="$(file_sha256 "$plugin_dir/$rel")"
      if [[ "$actual" != "$expected" ]]; then
        printf 'modified\t%s\n' "$rel"
      fi
    fi
  done < <(jq -r '.files | to_entries | sort_by(.key)[] | "\(.key)\t\(.value)"' "$sync_json")

  # Check for new files added downstream since the last sync.
  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$plugin_dir"/}"
    [[ "$rel" == "$devin_publish_sync_file" ]] && continue
    if ! jq -e --arg k "$rel" '.files | has($k)' "$sync_json" >/dev/null; then
      printf 'added\t%s\n' "$rel"
    fi
  done < <(find "$plugin_dir" -type f ! -name '.DS_Store' | sort)
}

# Print $file without the "Generated by 'dot skills sync'" notice line, so a
# rendered file and its downstream copy compare equal when only that differs.
strip_render_notice() {
  grep -v "^<!-- Generated by 'dot skills sync' from " "$1" || true
}

# True when $a and $b have the same content, ignoring the render notice line.
files_match_ignoring_notice() {
  local a="$1" b="$2"
  [[ -f "$a" && -f "$b" ]] || return 1
  cmp -s "$a" "$b" && return 0
  cmp -s <(strip_render_notice "$a") <(strip_render_notice "$b")
}

# Write the version of plugin file $rel as last published (at the newest commit
# in $repo_dir touching the sync manifest) to $out. A file the last publish did
# not have gives an empty base. Returns 1 when there is no git history to use.
devin_base_file() {
  local repo_dir="$1" rel="$2" out="$3" sync_commit
  git -C "$repo_dir" rev-parse --git-dir >/dev/null 2>&1 || return 1
  sync_commit="$(git -C "$repo_dir" log -1 --format=%H -- "$devin_publish_path/$devin_publish_sync_file" 2>/dev/null)"
  [[ -n "$sync_commit" ]] || return 1
  if ! git -C "$repo_dir" show "$sync_commit:$devin_publish_path/$rel" >"$out" 2>/dev/null; then
    : >"$out"
  fi
}

# 3-way merge into $out: our dotfiles copy $ours, the last published $base and
# the downstream $theirs. Missing $ours counts as empty. Returns 1 on conflict.
merge_devin_file() {
  local ours="$1" base="$2" theirs="$3" out="$4" ours_tmp=""
  if [[ ! -f "$ours" ]]; then
    ours_tmp="$(mktemp)"
    ours="$ours_tmp"
  fi
  local rc=0
  git merge-file -p "$ours" "$base" "$theirs" >"$out" 2>/dev/null || rc=1
  [[ -n "$ours_tmp" ]] && rm -f "$ours_tmp"
  return "$rc"
}

# Drop drift lines (from detect_devin_downstream_drift) that dotfiles already
# has: a modified/added file whose staged copy matches downstream, or whose
# 3-way merge (stage, last published, downstream) leaves the stage unchanged;
# or a deleted file that is also absent from the stage. Keeps everything else.
filter_backported_drift() {
  local drift="$1" stage_dir="$2" dest_dir="$3" repo_dir="${4:-}"
  local status rel base merged
  base="$(mktemp)"
  merged="$(mktemp)"
  while IFS=$'\t' read -r status rel; do
    [[ -n "$status" ]] || continue
    case "$status" in
      modified|added)
        files_match_ignoring_notice "$stage_dir/$rel" "$dest_dir/$rel" && continue
        if [[ -n "$repo_dir" && -f "$stage_dir/$rel" ]] \
          && devin_base_file "$repo_dir" "$rel" "$base" \
          && merge_devin_file "$stage_dir/$rel" "$base" "$dest_dir/$rel" "$merged" \
          && files_match_ignoring_notice "$merged" "$stage_dir/$rel"; then
          continue
        fi
        ;;
      deleted)
        [[ -e "$stage_dir/$rel" ]] || continue
        ;;
    esac
    printf '%s\t%s\n' "$status" "$rel"
  done <<<"$drift"
  rm -f "$base" "$merged"
}

# True when $stage_dir and $dest_dir have identical file contents (ignoring
# .dotfiles-sync.json and .DS_Store).
plugin_trees_match() {
  local stage_dir="$1" dest_dir="$2"
  local left_tmp right_tmp file rel rc=0

  [[ -d "$dest_dir" ]] || return 1
  left_tmp="$(mktemp)"
  right_tmp="$(mktemp)"

  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$stage_dir"/}"
    [[ "$rel" == "$devin_publish_sync_file" ]] && continue
    printf '%s\t%s\n' "$rel" "$(file_sha256 "$file")" >>"$left_tmp"
  done < <(find "$stage_dir" -type f ! -name '.DS_Store' | sort)

  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$dest_dir"/}"
    [[ "$rel" == "$devin_publish_sync_file" ]] && continue
    printf '%s\t%s\n' "$rel" "$(file_sha256 "$file")" >>"$right_tmp"
  done < <(find "$dest_dir" -type f ! -name '.DS_Store' | sort)

  cmp -s "$left_tmp" "$right_tmp" || rc=1
  rm -f "$left_tmp" "$right_tmp"
  return "$rc"
}

run_ai_tools_validator() {
  local repo_dir="$1" target_path="$2"
  local validator=""
  if [[ -f "$repo_dir/plugins/validate.mjs" ]]; then
    validator="$repo_dir/plugins/validate.mjs"
  elif [[ -f "$repo_dir/devin/scripts/validate.mjs" ]]; then
    validator="$repo_dir/devin/scripts/validate.mjs"
  else
    return 0
  fi

  if command -v bun >/dev/null 2>&1; then
    (cd "$repo_dir" && bun "$validator" "$target_path")
  elif command -v node >/dev/null 2>&1; then
    (cd "$repo_dir" && node "$validator" "$target_path")
  else
    warn "Neither bun nor node found; skipping $validator"
  fi
}

# dot skills publish [--dry-run] [--force] [--target-dir <path>]
cmd_skills_publish() {
  local dry_run=false force=false target_dir=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dry-run) dry_run=true; shift ;;
      --force) force=true; shift ;;
      --target-dir)
        [[ $# -ge 2 ]] || fail "--target-dir requires a path"
        target_dir="$2"
        shift 2
        ;;
      -h|--help)
        cat <<'HELP'
Usage: dot skills publish [--dry-run] [--force] [--target-dir <path>]

Publish .plugins/devin to SuppleCo/ai-tools (plugins/pruett) via a pull request.
Aborts if SuppleCo/ai-tools has merged edits (e.g. from Devin) since the last
sync unless --force is passed. Run 'dot skills pull' to inspect/backport them.
HELP
        return 0
        ;;
      *) fail "Unknown option for 'dot skills publish': $1" ;;
    esac
  done

  command -v jq >/dev/null 2>&1 || fail "jq is required for 'dot skills publish'"

  local src_dir="$repo_root/.plugins/devin"
  [[ -d "$src_dir" ]] || fail "Missing source plugin directory: $src_dir"

  if ! sync_rendered_skills --check >/dev/null; then
    fail "Rendered skills are out of sync. Run 'dot skills sync' first."
  fi

  local source_commit short_sha
  source_commit="$(git -C "$repo_root" rev-parse HEAD)"
  short_sha="$(git -C "$repo_root" rev-parse --short HEAD)"

  local work_tmp stage_dir repo_dir dest_dir drift status rel
  work_tmp="$(mktemp -d)"
  trap 'rm -rf "$work_tmp"; trap - RETURN' RETURN

  stage_dir="$work_tmp/stage"
  stage_devin_publish_tree \
    "$src_dir" "$stage_dir" \
    "$devin_publish_repo" "$devin_publish_base" "$devin_publish_path" "$devin_publish_name"

  if [[ -n "$target_dir" ]]; then
    [[ -d "$target_dir/.git" ]] || fail "--target-dir is not a git repo: $target_dir"
    repo_dir="$work_tmp/repo"
    git clone --quiet --no-local "$target_dir" "$repo_dir"
  else
    repo_dir="$work_tmp/repo"
    info "Fetching $devin_publish_repo ($devin_publish_base)..."
    clone_devin_target_repo "$devin_publish_repo" "$devin_publish_base" "$repo_dir"
  fi

  dest_dir="$repo_dir/$devin_publish_path"
  drift="$(detect_devin_downstream_drift "$dest_dir")"
  drift="$(filter_backported_drift "$drift" "$stage_dir" "$dest_dir" "$repo_dir")"
  if [[ -n "$drift" && "$force" == false ]]; then
    warn "Downstream changes detected in $devin_publish_repo/$devin_publish_path since last sync:"
    while IFS=$'\t' read -r status rel; do
      [[ -n "$status" ]] || continue
      printf '  %-10s %s\n' "$status" "$rel" >&2
    done <<<"$drift"
    fail "Refusing to overwrite downstream changes (likely a merged Devin PR). Run 'dot skills pull' to inspect/backport, or pass --force to overwrite."
  fi

  if plugin_trees_match "$stage_dir" "$dest_dir"; then
    info "$devin_publish_repo/$devin_publish_path is already up to date with .plugins/devin."
    return 0
  fi

  # Replace destination tree cleanly from stage_dir + sync manifest.
  rm -rf "$dest_dir"
  mkdir -p "$dest_dir"
  cp -Rp "$stage_dir"/. "$dest_dir"/
  write_devin_sync_manifest "$dest_dir" "$source_commit" "$dest_dir/$devin_publish_sync_file"

  if ! run_ai_tools_validator "$repo_dir" "$devin_publish_path"; then
    fail "Plugin validation failed against $devin_publish_repo/$devin_publish_path"
  fi

  git -C "$repo_dir" add -A "$devin_publish_path"
  local diff_stat
  diff_stat="$(git -C "$repo_dir" diff --cached --stat -- "$devin_publish_path")"

  if [[ "$dry_run" == true ]]; then
    info "Dry run — would publish to $devin_publish_repo ($devin_publish_path) on branch $devin_publish_branch:"
    printf '%s\n' "$diff_stat"
    return 0
  fi

  if [[ -n "$target_dir" ]]; then
    fail "--target-dir is only supported with --dry-run (omit --target-dir to open a PR on $devin_publish_repo)"
  fi

  command -v gh >/dev/null 2>&1 || fail "gh CLI is required to open/update the PR on $devin_publish_repo"

  git -C "$repo_dir" checkout -q -B "$devin_publish_branch"
  if [[ -z "$(git -C "$repo_dir" config user.name || true)" ]]; then
    git -C "$repo_dir" config user.name "dotfiles-sync[bot]"
  fi
  if [[ -z "$(git -C "$repo_dir" config user.email || true)" ]]; then
    git -C "$repo_dir" config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  fi

  local commit_msg pr_title pr_body existing_pr
  commit_msg="chore(plugins): sync ${devin_publish_name} plugin from pruett/dotfiles@${short_sha}"
  pr_title="chore(plugins): sync ${devin_publish_name} plugin from pruett/dotfiles"
  pr_body="$(cat <<BODY
Automated sync of the \`${devin_publish_name}\` Devin plugin from \`pruett/dotfiles\` (\`.plugins/devin\`).

- **Source commit:** \`https://github.com/pruett/dotfiles/commit/${source_commit}\`
- **Target path:** \`${devin_publish_path}/\`

\`\`\`
${diff_stat}
\`\`\`
BODY
)"

  git -C "$repo_dir" commit -q -m "$commit_msg"
  git -C "$repo_dir" push --quiet --force origin "HEAD:${devin_publish_branch}"

  existing_pr="$(gh pr list --repo "$devin_publish_repo" \
    --head "$devin_publish_branch" --base "$devin_publish_base" \
    --state open --json url --jq '.[0].url // empty')"

  if [[ -n "$existing_pr" ]]; then
    # REST, not 'gh pr edit': that also queries org fields a repo-scoped token cannot read.
    gh api -X PATCH "repos/$devin_publish_repo/pulls/${existing_pr##*/}" \
      -f title="$pr_title" -f body="$pr_body" >/dev/null
    info "Updated sync PR: $existing_pr"
  else
    existing_pr="$(gh pr create --repo "$devin_publish_repo" \
      --head "$devin_publish_branch" --base "$devin_publish_base" \
      --title "$pr_title" --body "$pr_body")"
    info "Opened sync PR: $existing_pr"
  fi
}

# Classify a relative path inside plugins/pruett/ for backporting to dotfiles:
#   manifest -> .devin-plugin/plugin.json (downstream-specific metadata)
#   template -> skills/<name>/... where .skills/<name> exists
#   shared   -> skills/<name>/... where <name> is in devin_shared_skills
#   direct   -> safe 1:1 copy into .plugins/devin/<rel>
classify_devin_pull_path() {
  local rel="$1" skill_name
  case "$rel" in
    .devin-plugin/plugin.json)
      printf 'manifest\n'
      return 0
      ;;
    skills/*/*)
      skill_name="${rel#skills/}"
      skill_name="${skill_name%%/*}"
      if [[ -d "$repo_root/.skills/$skill_name" ]]; then
        printf 'template\n'
        return 0
      fi
      if in_skill_list "$skill_name" ${devin_shared_skills[@]+"${devin_shared_skills[@]}"}; then
        printf 'shared\n'
        return 0
      fi
      ;;
  esac
  printf 'direct\n'
}

# Apply a downstream change to a .skills/ template: a new file is copied (minus
# the render notice); a changed file gets the base->downstream diff patched onto
# the template, so <!-- if:... --> blocks and newer dotfiles edits stay intact.
apply_devin_template_change() {
  local rel="$1" local_file="$2" base_file="$3" downstream_file="$4" expected_file="$5"
  local template="$repo_root/.skills/${rel#skills/}"
  local patch_file rc=0

  if [[ ! -f "$template" ]]; then
    [[ ! -f "$local_file" ]] || return 1
    mkdir -p "$(dirname "$template")"
    strip_render_notice "$expected_file" >"$template"
    return 0
  fi

  patch_file="$(mktemp)"
  diff -u "$base_file" "$downstream_file" >"$patch_file" || true
  patch -s -N "$template" <"$patch_file" >/dev/null 2>&1 || rc=1
  rm -f "$patch_file" "$template.orig" "$template.rej"
  return "$rc"
}

# dot skills pull [--apply] [--strict] [--target-dir <path>]
cmd_skills_pull() {
  local apply=false strict=false target_dir=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --apply) apply=true; shift ;;
      --strict) strict=true; shift ;;
      --target-dir)
        [[ $# -ge 2 ]] || fail "--target-dir requires a path"
        target_dir="$2"
        shift 2
        ;;
      -h|--help)
        cat <<'HELP'
Usage: dot skills pull [--apply] [--strict] [--target-dir <path>]

Show changes in SuppleCo/ai-tools (plugins/pruett) since the last
'dot skills publish' that dotfiles does not have yet. --target-dir points at an
ai-tools checkout, such as a proposal PR's merge ref.

With --apply, 3-way merges each change (dotfiles, last published, ai-tools)
into dotfiles: plain files in .plugins/devin/ directly, templated skills by
patching .skills/<name>/ and checking the 'dot skills sync' render matches the
merge (a mismatch is rolled back). Anything left is listed for a manual backport.

With --strict, exits 2 when anything still needs a manual backport.
HELP
        return 0
        ;;
      *) fail "Unknown option for 'dot skills pull': $1" ;;
    esac
  done

  command -v jq >/dev/null 2>&1 || fail "jq is required for 'dot skills pull'"

  local work_tmp repo_dir dest_dir stage_dir drift status rel kind local_file downstream_file
  local base_file expected_file
  work_tmp="$(mktemp -d)"
  trap 'rm -rf "$work_tmp"; trap - RETURN' RETURN

  if [[ -n "$target_dir" ]]; then
    [[ -d "$target_dir" ]] || fail "--target-dir does not exist: $target_dir"
    repo_dir="$target_dir"
  else
    repo_dir="$work_tmp/repo"
    info "Fetching $devin_publish_repo ($devin_publish_base)..."
    clone_devin_target_repo "$devin_publish_repo" "$devin_publish_base" "$repo_dir"
  fi

  dest_dir="$repo_dir/$devin_publish_path"
  if [[ ! -d "$dest_dir" ]]; then
    info "$devin_publish_repo/$devin_publish_path does not exist yet. Run 'dot skills publish' first."
    return 0
  fi

  stage_dir="$work_tmp/stage"
  stage_devin_publish_tree \
    "$repo_root/.plugins/devin" "$stage_dir" \
    "$devin_publish_repo" "$devin_publish_base" "$devin_publish_path" "$devin_publish_name"

  drift="$(detect_devin_downstream_drift "$dest_dir")"
  drift="$(filter_backported_drift "$drift" "$stage_dir" "$dest_dir" "$repo_dir")"
  if [[ -z "$drift" ]]; then
    info "No downstream changes in $devin_publish_repo/$devin_publish_path that dotfiles is missing."
    return 0
  fi

  info "Downstream changes in $devin_publish_repo/$devin_publish_path:"
  local manual_count=0 applied_count=0
  local templates_tmp="$work_tmp/templates"
  local patched_rels=()
  mkdir -p "$templates_tmp" "$work_tmp/base" "$work_tmp/expected"
  # Back up .skills/ so template patches that render wrong can be rolled back.
  [[ -d "$repo_root/.skills" ]] && cp -Rp "$repo_root/.skills" "$templates_tmp/skills"

  while IFS=$'\t' read -r status rel; do
    [[ -n "$status" ]] || continue
    if [[ "$status" == "untracked" ]]; then
      warn "$devin_publish_path is missing $devin_publish_sync_file; cannot diff against last sync."
      return 1
    fi

    kind="$(classify_devin_pull_path "$rel")"
    local_file="$repo_root/.plugins/devin/$rel"
    downstream_file="$dest_dir/$rel"
    base_file="$work_tmp/base/$rel"
    expected_file="$work_tmp/expected/$rel"
    mkdir -p "$(dirname "$base_file")" "$(dirname "$expected_file")"

    # Base for the 3-way merge: the last published version, else (no history)
    # the dotfiles copy, which makes it a plain 2-way overwrite.
    if ! devin_base_file "$repo_dir" "$rel" "$base_file"; then
      if [[ -f "$local_file" ]]; then cp "$local_file" "$base_file"; else : >"$base_file"; fi
    fi

    printf '\n=== [%s] %s (%s) ===\n' "$status" "$rel" "$kind"
    if [[ "$status" == "deleted" ]]; then
      printf 'Deleted downstream in %s/%s.\n' "$devin_publish_repo" "$devin_publish_path"
      manual_count=$((manual_count + 1))
      continue
    fi

    diff -u --label "last-published/$rel" --label "ai-tools/$devin_publish_path/$rel" \
      "$base_file" "$downstream_file" || true

    [[ "$apply" == true ]] || continue

    if ! merge_devin_file "$local_file" "$base_file" "$downstream_file" "$expected_file"; then
      warn "Conflict: dotfiles changed $rel since the last publish too — backport it by hand."
      manual_count=$((manual_count + 1))
      continue
    fi

    case "$kind" in
      direct)
        mkdir -p "$(dirname "$local_file")"
        cp "$expected_file" "$local_file"
        info "Applied to .plugins/devin/$rel"
        applied_count=$((applied_count + 1))
        ;;
      template)
        if apply_devin_template_change "$rel" "$local_file" "$base_file" "$downstream_file" "$expected_file"; then
          patched_rels+=("$rel")
        else
          warn "Could not patch .skills/${rel#skills/} — apply the diff above by hand and run 'dot skills sync'."
          manual_count=$((manual_count + 1))
        fi
        ;;
      shared)
        warn "Skipping auto-apply for vendored skill $rel — update upstream or home/.agents/skills/${rel#skills/}."
        manual_count=$((manual_count + 1))
        ;;
      manifest)
        warn "Skipping manifest $rel (managed separately per target)."
        manual_count=$((manual_count + 1))
        ;;
    esac
  done <<<"$drift"

  # Re-render patched templates and confirm each matches its 3-way merge.
  if [[ ${#patched_rels[@]} -gt 0 ]]; then
    sync_rendered_skills >/dev/null || fail "dot skills sync failed after patching templates"
    local bad_count=0
    for rel in "${patched_rels[@]}"; do
      files_match_ignoring_notice "$repo_root/.plugins/devin/$rel" "$work_tmp/expected/$rel" \
        || bad_count=$((bad_count + 1))
    done
    if [[ "$bad_count" -eq 0 ]]; then
      for rel in "${patched_rels[@]}"; do
        info "Applied to .skills/${rel#skills/}"
      done
      applied_count=$((applied_count + ${#patched_rels[@]}))
    else
      # Roll back every template patch and re-render; report each as manual.
      rm -rf "$repo_root/.skills"
      cp -Rp "$templates_tmp/skills" "$repo_root/.skills"
      sync_rendered_skills >/dev/null || fail "dot skills sync failed after rolling back templates"
      for rel in "${patched_rels[@]}"; do
        warn "Rolled back .skills/${rel#skills/}: render did not match the merge — apply the diff above by hand."
      done
      manual_count=$((manual_count + ${#patched_rels[@]}))
    fi
  fi

  if [[ "$apply" == true ]]; then
    info "Pull summary: $applied_count applied, $manual_count requiring manual review."
  else
    info "Re-run with 'dot skills pull --apply' to apply these to dotfiles."
    manual_count=$((manual_count + 1))
  fi

  if [[ "$strict" == true && "$manual_count" -gt 0 ]]; then
    return 2
  fi
}
