# Closing

The close branch of `sdlc-review`, for `/sdlc-review close <slug>`. Every task's PR has passed
its post-build gate and is merge-ready. Ask the user once to merge them all, merge them on the
user's yes, and close the loop.

## Inputs

<!-- if:local -->
- The PRD: `~/.sdlc/prd/<slug>/prd.md`.
- The PRs: one per row of the PRD's Tasks, named in the PRD's Log.
<!-- endif -->
<!-- if:devin -->
- The PRD: in the **`prd` Executor app** (`prdId`, or `tools.prd.list({ linearId })`; plus the Linear ticket URL).
- The PRs: one per row of the PRD's Tasks, named in the PRD's Log (`tools.prd.listLog({ prdId })`).
<!-- endif -->

## Goal and completion criteria

You update PRs, merge on explicit approval, and close the ticket. A PR needing code changes is
not yours to fix — report what you found instead. Follow the causal order below:

1. **Confirm merge-readiness:** Read each PR with
   `gh pr view <n> --json state,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup,headRefOid`,
   its comments, and its review threads. Confirm:
   - the latest automated verdict comment (`Verify's proof @ <full head SHA>` or
     `Review verdict @ <full head SHA>`) reports `done` with empty `Act on` at the current full
     `headRefOid`, cross-checked against the PRD's Log (or, for trivial low-risk chores exempted
     from Verifier by the gating policy, Builder's green head SHA matches the PRD's Log);
   - required checks have passed and no thread is open;
   - GitHub permits merging with its own required reviews and branch protections satisfied (never
     treat a bot verdict comment as a GitHub approval or alter human reviews).
   If any PR is not merge-ready — or if checks or threads cannot be read — report it and stop.
2. **Ask once to merge:** Prompt the user once for all PRs together — one line per PR (link,
   verdict @ head SHA, checks passed, threads resolved, `Not live until` / flag state) — and wait
   for explicit yes.
3. **Merge and verify default branch:** On the user's yes, merge in the order the tasks' `after`
   column requires. Confirm each merge completed with `gh pr view <n> --json state,mergedAt`
   (GitHub merge queues make `gh pr merge` asynchronous; a queued merge is still open). After the
   last merge, run the repo's full checks on the default branch at the merge SHA or read its CI
   run for that SHA; escalate any failure with its output.
4. **Close the loop:**
<!-- if:local -->
   Close the ticket named in the PRD's `Source` with the PR links. Remove worktrees and branches
   this work created (leaving any another session uses). Write the closing report from command
   output (each PR's merge SHA and `mergedAt`, plus each PR's `Not live until` line from its
   body) and append it dated to `~/.sdlc/prd/<slug>/prd.md`'s Log.
<!-- endif -->
<!-- if:devin -->
   Write the closing report from command output (each PR's merge SHA and `mergedAt`, plus each
   PR's `Not live until` line from its body), append it to the PRD's Log with
   `tools.prd.appendLog`, post a short closing comment with PR links on the Linear ticket, and close
   the ticket.
<!-- endif -->

## Finishing

End with one of:
- The closing report and the next command: `/sdlc-learn <slug>`.
- Why the close failed.
- The question you are waiting on.
