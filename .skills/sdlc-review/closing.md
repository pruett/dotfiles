# Closing

The close branch of sdlc-review, for `/sdlc-review close <slug>`. Every task's PR
has passed its own review and is merge-ready. Your job is to ask the user once to merge them
all, merge them on the user's yes, and close the loop.

## Inputs

<!-- if:local -->
- The PRD: `~/.sdlc/prd/<slug>/prd.md`.
- The PRs: one per row of the PRD's Tasks, named in the PRD's Log.
<!-- endif -->
<!-- if:devin -->
- The PRD: the **Linear Document** attached to the Linear ticket (plus the Linear ticket URL).
- The PRs: one per row of the PRD's Tasks, named in the PRD Document's Log.
<!-- endif -->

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
   `gh pr view <n> --json state,mergedAt`; a queued merge is still open. After the last merge, run the
   repo's full checks on the default branch at the merge SHA, or read its CI run for that SHA.
   A failure there goes to the user with its output.
   Done when every PR reads MERGED and the default branch's checks have passed at that SHA.

4. Close the loop. Close the ticket the PRD's Source names, with the PR links.
<!-- if:local -->
   Remove the worktrees and branches this work made, and leave any that another session is in.
   Write the closing report from command output, never from memory: each PR with its merge SHA
   and `mergedAt`, then each PR's "Not live until" line from its body, since no phase confirms
   the change is running. Add the report to `~/.sdlc/prd/<slug>/prd.md`'s Log, dated.
   Done when the report shows no open PR and no worktree left, and every PR's "Not live until"
   is listed.
<!-- endif -->
<!-- if:devin -->
   Write the closing report from command output, never from memory: each PR with its merge SHA
   and `mergedAt`, then each PR's "Not live until" line from its body, since no phase confirms
   the change is running. Append the dated closing report to the PRD Document's Log via
   `update_document`, post a short closing comment with PR links on the Linear ticket, and close
   the ticket.
   Done when every PR reads MERGED, the Linear ticket is closed with the report, and every PR's
   "Not live until" is listed.
<!-- endif -->

## Finishing

End with one of:
- The closing report, and the line that starts the last phase: `/sdlc-learn <slug>`.
- Why the close failed.
- The question you are waiting on.
