#!/usr/bin/env bash
# Backport SuppleCo/ai-tools plugins/pruett changes into pruett/dotfiles.
#
# plugins/pruett is published from dotfiles (publish-devin-plugin.yml). Devin
# proposes changes there as PRs that are never merged in ai-tools. For each
# open proposal (and anything that reached ai-tools main anyway) this opens or
# updates a dotfiles PR; once dotfiles has the change, the proposal is closed.
#
# Env: AI_TOOLS_TOKEN (read + PR write on SuppleCo/ai-tools),
#      GH_TOKEN (contents + PR write on this repo), GITHUB_REPOSITORY.
set -euo pipefail

ai_repo="SuppleCo/ai-tools"
plugin_path="plugins/pruett"
publish_branch="sync/dotfiles-pruett"
root="$(git rev-parse --show-toplevel)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
rm -f "$work/failed"  # set from subshells via a marker file

ai_gh() { GH_TOKEN="$AI_TOOLS_TOKEN" gh "$@"; }

git -C "$root" config user.name "github-actions[bot]"
git -C "$root" config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git -C "$root" fetch -q origin main

ait="$work/ai-tools"
git clone -q "https://x-access-token:${AI_TOOLS_TOKEN}@github.com/${ai_repo}.git" "$ait"

# backport <dotfiles-branch> <title> <body-intro> -> prints result: none|pr|empty
# Runs dot skills pull against the current $ait checkout on a fresh branch from
# main, and opens/updates a dotfiles PR when there is anything to backport.
backport() {
  local branch="$1" title="$2" intro="$3" rc=0 log="$work/pull.log"
  git -C "$root" checkout -q -B "$branch" origin/main
  git -C "$root" clean -qfd

  (cd "$root" && ./dot/bin/dot skills pull --apply --strict --target-dir "$ait") >"$log" 2>&1 || rc=$?
  cat "$log" >&2
  if [[ "$rc" -ne 0 && "$rc" -ne 2 ]]; then
    echo "::error::dot skills pull failed (exit $rc) for $branch" >&2
    : >"$work/failed"
    echo failed
    return 0
  fi
  if grep -q "that dotfiles is missing" "$log"; then
    echo none
    return 0
  fi

  git -C "$root" add -A
  git -C "$root" commit -q --allow-empty -m "$title"
  # Skip the push when the branch already holds the same tree.
  if git -C "$root" fetch -q origin "$branch" 2>/dev/null \
    && git -C "$root" diff --quiet FETCH_HEAD HEAD; then
    :
  else
    git -C "$root" push -q --force origin "HEAD:$branch"
  fi

  {
    echo "$intro"
    echo
    if [[ "$rc" -eq 2 ]]; then
      echo "> [!WARNING]"
      echo "> Some changes could not be applied automatically. Apply them by hand on this branch (see the log), then run \`dot skills sync\`."
      echo
    fi
    echo "Merging this publishes the change back to \`$ai_repo\` (\`publish-devin-plugin.yml\`)."
    echo
    echo "<details><summary>dot skills pull log</summary>"
    echo
    echo '```diff'
    head -c 50000 "$log"
    echo '```'
    echo "</details>"
  } >"$work/body.md"

  local pr
  pr="$(gh pr list --head "$branch" --state open --json url --jq '.[0].url // empty')"
  if [[ -n "$pr" ]]; then
    gh api -X PATCH "repos/$GITHUB_REPOSITORY/pulls/${pr##*/}" \
      -f title="$title" -F body=@"$work/body.md" >/dev/null
    echo "Updated $pr" >&2
    echo pr
  else
    pr="$(gh pr create --head "$branch" --base main --title "$title" --body-file "$work/body.md")"
    echo "Opened $pr" >&2
    echo new
  fi
  if [[ "$rc" -eq 2 ]]; then : >"$work/failed"; fi
  return 0
}

# 1. Changes that reached ai-tools main without going through dotfiles.
git -C "$ait" checkout -q main
backport "sync/ai-tools-backport" \
  "chore(skills): backport changes merged into $ai_repo" \
  "Changes merged straight into \`$ai_repo\` \`$plugin_path\` (not through a proposal PR)." >/dev/null

# 2. Open proposal PRs touching plugins/pruett.
proposals="$(ai_gh pr list --repo "$ai_repo" --state open --limit 100 \
  --json number,title,url,headRefName,files \
  --jq ".[] | select(.headRefName != \"$publish_branch\")
             | select([.files[].path | startswith(\"$plugin_path/\")] | any)
             | [.number, .url, ([.files[].path | startswith(\"$plugin_path/\") | not] | any), .title] | @tsv")"

while IFS=$'\t' read -r number url has_other title; do
  [[ -n "$number" ]] || continue
  branch="backport/ai-tools-$number"
  echo "::group::$ai_repo#$number $title" >&2

  # Rejected: the dotfiles PR for this proposal was closed without merging.
  rejected="$(gh pr list --head "$branch" --state closed --json mergedAt,url \
    --jq '[.[] | select(.mergedAt == null)][0].url // empty')"
  open_pr="$(gh pr list --head "$branch" --state open --json url --jq '.[0].url // empty')"
  if [[ -n "$rejected" && -z "$open_pr" ]]; then
    ai_gh pr close "$number" --repo "$ai_repo" \
      --comment "Not taken into \`pruett/dotfiles\` (backport PR closed without merging). Closing this proposal." >/dev/null
    echo "Closed rejected proposal $url" >&2
    echo "::endgroup::" >&2
    continue
  fi

  # The PR merged into current main, as GitHub computes it.
  if ! git -C "$ait" fetch -q origin "refs/pull/$number/merge:refs/proposal/$number" 2>/dev/null; then
    echo "::warning::$url does not merge cleanly into main; skipping until it does." >&2
    echo "::endgroup::" >&2
    continue
  fi
  git -C "$ait" checkout -q "refs/proposal/$number"

  result="$(backport "$branch" \
    "feat(skills): backport $ai_repo#$number — $title" \
    "Backport of proposal $url (\`$plugin_path\`).")"

  case "$result" in
    none)
      if [[ "$has_other" == "true" ]]; then
        if ! ai_gh pr view "$number" --repo "$ai_repo" --json comments \
          --jq '.comments[].body' | grep -q "landed in \`pruett/dotfiles\`"; then
          ai_gh pr comment "$number" --repo "$ai_repo" --body \
            "The \`$plugin_path\` part of this PR landed in \`pruett/dotfiles\` and publishes from there. Drop those files from this PR before merging the rest." >/dev/null
        fi
      else
        ai_gh pr close "$number" --repo "$ai_repo" --comment \
          "Landed in \`pruett/dotfiles\`; it reaches \`main\` here with the next \`$publish_branch\` publish. Closing this proposal." >/dev/null
        echo "Closed landed proposal $url" >&2
      fi
      ;;
    new)
      ai_gh pr comment "$number" --repo "$ai_repo" --body \
        "Proposal received: backported to \`pruett/dotfiles\` for review. Do not merge this PR; \`$plugin_path\` publishes from dotfiles, and this PR closes itself once the change lands." >/dev/null
      ;;
  esac
  echo "::endgroup::" >&2
done <<<"$proposals"

git -C "$root" checkout -q main 2>/dev/null || true
[[ ! -e "$work/failed" ]]
