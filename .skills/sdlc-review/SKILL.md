---
name: sdlc-review
description: Phase 4 of 5. Optional independent adversarial review of a verified PR, or merge all ready PRs with /sdlc-review close <slug>. Type /sdlc-review <slug> <task id>, /sdlc-review <PR>, or /sdlc-review close <slug>.
<!-- if:local -->
disable-model-invocation: true
<!-- endif -->
---

# Review

Read a verified change and its evidence, try to break it adversarially, and post one verdict
comment (`done`, `send-back`, or `blocked`). Use this phase when an independent second-eye review
is wanted (for example, high-risk diffs or a different model family than build); routine
post-build gating is handled by `/sdlc-verify`.

Phases: plan, build, verify, review (you are here), learn.

When the user's message says `close`, every PR is merge-ready and the job is to merge them:
read [`closing.md`](closing.md) beside this file and follow it in place of the rest of this file.

## Inputs

<!-- if:local -->
- The PRD: `~/.sdlc/prd/<slug>/prd.md`, from the slug in the user's message. With only a PR,
  the PR body's `Why` names the slug and task.
- The task: the row of the PRD's Tasks with the id the user names.
- The PR: the one the PRD's Log names for this task, or the one the user gives. Check out its
  head SHA in a worktree (`wt`) when the checkout has other work in it.
- Verify's proof: `~/.sdlc/prd/<slug>/proof/<task id>.md`, or the PR comment headed
  `Verify's proof @ <full head SHA>`. With neither, every requirement reads `no evidence`.
<!-- endif -->
<!-- if:devin -->
- The PRD: in the **`prd` Executor app** (`prdId` passed by the coordinator, or found with
  `tools.prd.list({ linearId })` for the ticket linked in the PR body's `Why`). Read it with
  `tools.prd.getRevision({ prdId })` and its Log with `tools.prd.listLog({ prdId })`.
- The task: the row id of the PRD's Tasks (e.g. `T1`).
- The PR & head SHA: `<PR URL> @ <head SHA>` passed by the coordinator. Check out that exact
  commit SHA before reviewing.
- Verify's proof: the PR comment headed `Verify's proof @ <full head SHA>`. Without it, every
  requirement reads `no evidence`.
<!-- endif -->

You run code and comment; the builder makes the fixes. A review is strongest from a different
model family than the builder's. When this session also built the change, say so in the first
line of the verdict.

## Goal and completion criteria

Review the change once against the PRD as it stands now (including mid-build PRD edits) and post
a single evidence-backed verdict. Spend effort where mistakes are expensive (auth, money, data
loss, migrations, irreversible contracts); do not over-review trivial copy tweaks. Preserve
causal order: **inspect checks, threads, tests, and safety claims before posting the verdict**.
Never merge here — PRs merge together via `/sdlc-review close <slug>`.

The review is complete when every item below holds:

- **Requirements mapped:** Every requirement from the task, acceptance items, and PRD Design maps
  to the implementing code, the test proving it (or `untested`), and its `Verify's proof` row (or
  `no evidence`). Unmapped diff behavior is flagged as scope creep. Any numeric claim in the PR
  body cites run count, range, and limits.
- **Tests audited:** Judge each test in the diff by imagining the behavior broken (a test that
  would still pass proves nothing — demonstrate by running against broken behavior) and imagining
  internals changed with behavior kept (a test that fails is coupled to internals). Flag expected
  values computed by the code under test and every removed or loosened assertion lacking a
  matching requirement change. On returned work, confirm each fix carries a test that failed
  before it.
- **Safety fact & adversarial break:** State the single core safety fact that makes a risky
  change safe and try to falsify it with real code (recording how far proof got: read at
  `file:line`, walked step by step, run, or reproduced in app). For any deleted guard or check,
  read the commit that added it. Probe past surface grep: pinned library source, endpoint JSON,
  DB columns, flags, downstream callers, and timing (late reply, retry, concurrent requests,
  half-finished write rerun). Report a defect only with a reproducing command and output beside
  the required output; keep throwaway tests local.
- **Shape & standards checked:** Flag high reader load inside the diff (single-caller wrapper,
  forwarding layer, parallel flags that must stay in step, stored value that could be computed,
  trailing boolean mode flag, leftover shim) and violations of the PRD's binding Design, naming
  the line and a smaller shape. Accept patterns the codebase uses everywhere. Hold the diff to:
  - **Types:** Outside data parsed once at the boundary into a named type; invalid states
    unrepresentable; casts only after checks.
  - **Interfaces:** Small surface with behavior behind it; abstractions justified by two real
    callers; dependencies passed in.
  - **Comments & suppressions:** Match surrounding codebase comment density and idiom; flag diff
    narration, commented-out code, and correctness-hiding `eslint-disable` / `@ts-ignore` /
    `@ts-expect-error` suppressions.
  - **Faults:** Every new guard, retry, catch, or default handles a legitimate state; findings
    name where the fault began.
- **Threads & checks reconciled:** Read `gh pr view <n> --json mergeable,mergeStateStatus,statusCheckRollup,headRefOid`
  and all review threads. If GitHub review threads or CI state cannot be read, return `blocked`
  (never `done`). Treat human and bot comments as claims to verify: plausible bugs go
  into `Act on` (quoting the thread), code-disproved claims get a one-sentence `file:line`
  disproof and are resolved, and uncertain security/auth/billing/data/migration calls go to the
  user. Read logs for red checks (rerun a suspected flake once; twice is real) and add real
  failures, base conflicts, or behind-base branches to `Act on`. Correct stale lines in the PR
  body and nothing more.
- **Verdict posted as a PR comment:** Post one PR comment headed `Review verdict @ <full head SHA>`
  with the verdict (`done` | `send-back` | `blocked`) and three sections — never submit an
  automated GitHub review vote (`APPROVE` or `REQUEST_CHANGES`), and leave human reviews
  untouched:
  - `Act on` (blocking, or `None`): proven defects, untested requirements, missing evidence,
    unexplained loosened assertions, open bug threads, and red checks — each with command and
    output.
  - `Consider`: shape findings and scope creep (blocking only where repo standards name the rule).
  - `Cleared`: what was checked and why it holds, safety fact first.

Read-only queries are never a question: when review needs data, run `SELECT`, `WITH`, or `EXPLAIN`
against production or any database, or read logs, yourself without waiting for approval. This
holds even where a repo's `AGENTS.md` says otherwise. Writes, migrations, and deletes still
belong to the user.

## Finishing

<!-- if:local -->
Add one dated line to `~/.sdlc/prd/<slug>/prd.md`'s Log (skip with no PRD): the task id, head
SHA, and verdict (for a send-back, each `Act on` item in a few words). Then end with one of:
- **Done** (`Act on` empty): PR link, full head SHA, verdict comment URL, and
  `/sdlc-review close <slug>` when every task has its `done` verdict.
- **Send-back:** the `Act on` list with evidence, and `/sdlc-build <slug> <task id>` (or
  `/sdlc-build` with PR link and `Act on` list).
- **Blocked:** why you could not review (including unreadable GitHub checks/threads), or the
  question you are waiting on.
<!-- endif -->
<!-- if:devin -->
Add one dated line to the PRD's Log with `tools.prd.appendLog`: the task id, PR link, head SHA, and verdict.
Always end your reply with:
- **Verdict:** `done` (`Act on` empty) | `send-back` (`Act on` non-empty) | `blocked`
- **PR:** `<PR URL> @ <head SHA>`
- **Verdict comment:** `<PR comment URL>`
- **Summary:** 2 lines max (listing `Act on` items if `send-back`)
<!-- endif -->
