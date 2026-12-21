# Publish .plugins/devin to SuppleCo/ai-tools (plugins/pruett) via PR.
# One-way mirror: pruett/dotfiles is the single source of truth.
#
# Runs on stock macOS /bin/bash 3.2 and Linux bash (GitHub Actions).

devin_publish_repo="${DEVIN_PUBLISH_REPO:-SuppleCo/ai-tools}"
devin_publish_base="${DEVIN_PUBLISH_BASE:-main}"
devin_publish_path="${DEVIN_PUBLISH_PATH:-plugins/pruett}"
devin_publish_name="${DEVIN_PUBLISH_NAME:-pruett}"
devin_publish_branch="${DEVIN_PUBLISH_BRANCH:-sync/dotfiles-pruett}"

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
     | .description = "Kevin Pruett Devin plugin (synced from pruett/dotfiles): Executor MCP config, SDLC phase skills, and bot operating manuals"
     | .homepage = $home
     | .repository = $repo' \
    "$manifest_src" >"$manifest_dst"
}

# Shallow clone $target_repo at $target_base into $clone_dir.
# Uses GH_TOKEN over HTTPS when set (CI), otherwise gh repo clone (local SSH/HTTPS).
clone_devin_target_repo() {
  local target_repo="$1" target_base="$2" clone_dir="$3"
  if [[ -n "${GH_TOKEN:-}" ]]; then
    git clone --quiet --depth 1 --branch "$target_base" \
      "https://x-access-token:${GH_TOKEN}@github.com/${target_repo}.git" "$clone_dir"
  else
    command -v gh >/dev/null 2>&1 || fail "gh CLI is required (or set GH_TOKEN)"
    gh repo clone "$target_repo" "$clone_dir" -- --quiet --depth 1 --branch "$target_base"
  fi
}

# True when $stage_dir and $dest_dir have identical file contents (ignoring .DS_Store).
plugin_trees_match() {
  local stage_dir="$1" dest_dir="$2"
  local left_tmp right_tmp file rel rc=0

  [[ -d "$dest_dir" ]] || return 1
  left_tmp="$(mktemp)"
  right_tmp="$(mktemp)"

  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$stage_dir"/}"
    printf '%s\t%s\n' "$rel" "$(file_sha256 "$file")" >>"$left_tmp"
  done < <(find "$stage_dir" -type f ! -name '.DS_Store' | sort)

  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    rel="${file#"$dest_dir"/}"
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

# dot skills publish [--dry-run] [--target-dir <path>]
cmd_skills_publish() {
  local dry_run=false target_dir=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dry-run) dry_run=true; shift ;;
      --target-dir)
        [[ $# -ge 2 ]] || fail "--target-dir requires a path"
        target_dir="$2"
        shift 2
        ;;
      -h|--help)
        cat <<'HELP'
Usage: dot skills publish [--dry-run] [--target-dir <path>]

Publish .plugins/devin to SuppleCo/ai-tools (plugins/pruett) via a pull request.
One-way mirror: edit manuals and skills in pruett/dotfiles, never downstream.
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

  local work_tmp stage_dir repo_dir dest_dir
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
  if plugin_trees_match "$stage_dir" "$dest_dir"; then
    info "$devin_publish_repo/$devin_publish_path is already up to date with .plugins/devin."
    return 0
  fi

  # Replace destination tree cleanly from stage_dir.
  rm -rf "$dest_dir"
  mkdir -p "$dest_dir"
  cp -Rp "$stage_dir"/. "$dest_dir"/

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
Automated one-way sync of the \`${devin_publish_name}\` Devin plugin from \`pruett/dotfiles\` (\`.plugins/devin\`).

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

  enable_sync_pr_auto_merge "$devin_publish_repo" "${existing_pr##*/}"
}

# Squash-merge the sync PR once its required checks pass. GraphQL, not
# 'gh pr merge --auto': that also queries fields a repo-scoped token cannot
# read. If the checks already passed, GitHub refuses auto-merge, so merge now.
enable_sync_pr_auto_merge() {
  local repo="$1" number="$2" node_id
  node_id="$(gh api "repos/$repo/pulls/$number" --jq .node_id)"
  # shellcheck disable=SC2016 # $id is a GraphQL variable
  if gh api graphql \
      -f query='mutation($id: ID!) { enablePullRequestAutoMerge(input: {pullRequestId: $id, mergeMethod: SQUASH}) { clientMutationId } }' \
      -f id="$node_id" >/dev/null 2>&1; then
    info "Auto-merge (squash) enabled on $repo#$number"
  elif gh api -X PUT "repos/$repo/pulls/$number/merge" -f merge_method=squash >/dev/null 2>&1; then
    info "Merged $repo#$number"
  else
    warn "Could not enable auto-merge on $repo#$number; merge it by hand"
  fi
}
