# Closing

The close branch of [phase-review](SKILL.md), for `/phase-review close <slug>`. Every task's PR
has passed its own review and is merge-ready. Your job is to ask the user once to merge them
all, merge them on the user's yes, and close the loop.

## Inputs

- The PRD: `~/.agent-board/prd/<slug>/prd.md`.
- The PRs: one per row of the PRD's Tasks, named in the PRD's Log.

## Closing

Take the steps in order. Each ends on a "done when". You update the PRs and the ticket, and you
merge. A PR that needs a change to its code is not yours to fix: tell the user what you found.

1. Read the state of each PR: `gh pr view <n> --json state,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup,headRefOid`.
   Its head is the commit its review approved (the PRD's Log has the SHA), its checks have
   passed, and no thread is open.
   Done when every PR reads merge-ready, or you have told the user about each one that does not.

2. Ask the user once, for all the PRs together, with one line per PR (link, checks passed,
   threads resolved, flag state). Then stop.

3. On the user's yes, merge in the order the tasks' "after" gives. Read each merge back with
   `gh pr view <n> --json state,mergedAt`; a queued merge is still open.
   Done when every PR reads MERGED.

4. Close the loop. Close the ticket the PRD's Source names, with the PR links. Remove the
   worktrees and branches this work made, and leave any that another session is in. Write the
   closing report from command output, never from memory: each PR with its merge SHA and
   `mergedAt`, then each PR's "Not live until" line from its body, since no phase confirms the
   change is running. Add the report to the PRD's Log, dated.
   Done when the report shows no open PR and no worktree left, and every PR's "Not live until"
   is listed.

## Finishing

End with one of:
- The closing report, and the line that starts the last phase: `/phase-learn <slug>`.
- Why the close failed.
- The question you are waiting on.
