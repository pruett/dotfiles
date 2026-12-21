---
name: sdlc-build
description: Phase 2 of 5. Build one task from a PRD, updating the plan in place if requirements shift, and open a PR proving each acceptance item. Type /sdlc-build <slug> <task id>, or /sdlc-build <brief>.
<!-- if:local -->
disable-model-invocation: true
<!-- endif -->
---

# Build

Implement one scoped task, keep the PRD accurate if new or changing requirements surface
mid-build, and open a clean, tested PR ready for verification.

Phases: plan, build (you are here), verify, review, learn.

## Inputs

<!-- if:local -->
- The PRD: `~/.sdlc/prd/<slug>/prd.md`, from the slug in the user's message.
- The task: the row of the PRD's Tasks with the id the user names. With one row, that row.
- With no PRD, the user's message is a brief and the whole task. Write its acceptance items
  first and show them in your first reply; the rest of this skill reads "the PRD" as that
  brief.
<!-- endif -->
<!-- if:devin -->
- The PRD: in the **`prd` Executor app** (passed by Aristotle or K2 as ticket URL + `prdId`). Read
  it with `tools.prd.getRevision({ prdId })`. When requirements change, save a new revision (see
  Updating the PRD mid-build) — never overwrite the ticket description or create a second PRD.
- The task: the row of the PRD's Tasks with the id passed (e.g. `T1`). With one row, that row.
- With no PRD, the message is a brief and the whole task. Write its acceptance items first; the
  rest of this skill reads "the PRD" as that brief.
- Optional **Budget / pacing** (`quick` vs `thorough`, plus session time limit when given):
  calibrate extra edge-case exploration to the budget while keeping core tests and repo checks
  intact.
<!-- endif -->
- Returned work: when findings arrive from verify or review (or the PRD's Log has a send-back
  for this task), see Returned work.

<!-- if:local -->
Work in the row's repo on a branch cut from the row's base, never on the default branch. Use a
git worktree (`wt`) when the checkout has other work in it.
<!-- endif -->
<!-- if:devin -->
Work in the row's repo on a dedicated branch cut from the row's `base`, never on the default
branch. On a send-back, check out and push new commits onto the existing PR branch.
<!-- endif -->

When Figma is a design source, follow [Figma access](figma-access.md) before implementing
design-dependent work.

## Goal and completion criteria

Deliver a minimal, well-tested PR covering every acceptance item of the task row. Preserve causal
order where it matters: **write a failing test or repro before implementing the fix**, and **pass
repo checks before opening the PR**. Your work ends at an open PR — never merge here.

The build is complete when every item below holds:

- **Grounded in the codebase:** You have read the task, its acceptance items, the PRD's `Kind`
  and `Design`, the repo's `AGENTS.md` check commands, and the nearest reference implementation
  (`file:line`). For a bug, you ran the PRD's repro. Where the PRD has no `Design`, name the data
  the change reads and writes before writing tests.
- **Red before green:** Every acceptance item has a narrow test through the public interface (or
  a repro script/command where no cheap test path exists) that failed first for the reason the
  item describes (for a bug, commit the failing test before the fix; for a behavior-preserving
  refactor, write a pin test that passes before and after). For cross-repo slices, test your side
  against the Design's contract and fake the other side at that contract.
- **Minimal, clean implementation:** Each check turns green with the smallest change; honor the
  PRD's binding Design (contracts, shared types, data model) while treating within-task
  signatures and layout as suggestions. Narrow external or `unknown` inputs at boundaries with
  real types or schemas rather than `as` casts, keep module seams narrow and deep, and avoid
  adding abstractions for single callers. Match the reference on empty, zero, and out-of-range
  input unless the PRD says otherwise, and delete code made dead.
  - Fix a failing test in the code, never in the test; loosen or delete an assertion only when
    the requirement changed, updating the PRD to match and noting it under `Unsure`.
  - For a refactor: keep the pin green at every step, move all callers and delete the old API
    with no shim (script large caller moves and commit the script), search strings/docs after
    renames, and note unrelated bugs under `Unsure` rather than fixing them.
- **Edge cases broken and tested:** Cover every failure mode present in your diff with a test
  (or a one-line `file:line` note explaining why it cannot happen):
  - `await` followed by a state write or navigation (timeout, unmounted/left, concurrent call).
  - Check-then-write or repeatable job (two running concurrently — hold lock across check+write).
  - External call or empty input (errors, timeouts, empty — refuse or report, never return a
    silent default).
  - Async/retried job (row changes between enqueue and run).
  - Human/shell input (missing optional fields, alternate forms).
  - Multi-step write or re-runnable command (stops halfway, resumes cleanly on rerun).
- **Automated proof & checks green:** The task's verify command, the repo's full check suite, and
  (for bugs) the PRD's repro all pass on the final commit. A failure is yours until you show the
  exact test fails identically on the base branch. For any performance claim, report the exact
  command, baseline vs. new number, sample count and variance, and what limits it (confirming the
  run measured the real bottleneck).
  - **Proof ownership:** Builder owns automated tests, edge-case coverage, and repo checks;
    Verifier owns running-app proof and 390px/1440px UI screenshots on the finished PR. Only
    launch the app and capture screenshots here when verifying directly with no separate Verifier
    phase.
- **Clean diff:** Review `git diff <base>...HEAD`, revert lines unrelated to the acceptance
  items, and hold every remaining line to Standards below.
- **PR pushed and opened:** Push the branch and open the PR ready for review with a concise body
  (short enough that a reviewer reads it in under a minute, following Writing standards below)
  containing these headings:
<!-- if:local -->
  - `Why`: one sentence with the PRD's slug and task id.
<!-- endif -->
<!-- if:devin -->
  - `Why`: one sentence with the Linear ticket link/ID, PRD slug, and task id.
<!-- endif -->
  - `What changed`: one line per file or module.
  - `Acceptance`: one row per item with the test or check that proves it (put verbose failing and
    passing output in a PR comment and link it).
  - `Checks`: each command run and its result line.
  - `Not live until`: any build, restart, migration, or flag needed before a person sees the
    change, or `nothing`.
  - `Unsure`: choices not settled by the task, mid-build PRD edits, and deferred follow-ups.
  Paste paths, SHAs, and numbers from real command output; omit anything you did not verify.

## Updating the PRD mid-build

Real code often reveals facts the plan could not see. Edit the PRD in place whenever new or
changing requirements appear:
- Update `Acceptance`, `Scope`, `Verify plan`, `Design`, `Decisions`, `Unknowns`, or `Tasks`
  directly (for example: expanding a row's `files`, adjusting a contract or shape, settling an
  Unknown, or splitting a follow-up `Tasks` row when the slice grows too wide).
- Confirm any newly added `files` do not collide with another currently running sibling row;
  if they do, split or order with `after`.
- Append a dated line to the PRD's `Log` stating what changed and why, and note the plan change
  under `Unsure` in the PR body so verify and review judge against the updated PRD.
<!-- if:devin -->
- Save the edit as a new revision: read the head with `tools.prd.getRevision({ prdId })`, change
  the Markdown, and call `tools.prd.revise({ expected: { prdId, revisionId }, markdown, actor })`.
  A stale-write error means another worker saved first: read the head again and reapply your
  edit. The Log line goes through `tools.prd.appendLog({ prdId, line, actor })`, not into the
  Markdown. Report the new `revisionId` in your Summary.
<!-- endif -->

## Returned work

When verify or review sends findings back, take each finding in turn: write a test that fails on
the current head, fix it, then rerun the full checks and the tests from every earlier finding.
Add commits on top; keep history intact. If a finding comes back a second time, state and test the
shared assumption both failed fixes relied on, then escalate with what you found and a simpler
design.

## When to stop and ask

Keep moving on reversible technical decisions (update the PRD and log your choice). Stop and
ask the user, with your question and recommended default, only when:
- two fixes for the same failure have both failed (first test what both assumed),
- execution requires a reserved external action (`deploy`, `secrets`, `spending`,
  `delete-remote`, `prod-write`), or
- a product/business requirement changed in a way that cannot be reversed safely and has no
  clear default.

Read-only queries are never a question: when the task needs data, run `SELECT`, `WITH`, or
`EXPLAIN` against production or any database, check `tools.memory.search` (`scope: "repo"`) or
read-only Executor inspection tools (e.g. `tools.heroku.logs.recent`, `apps.info`), or read logs
yourself without waiting for approval. This holds even where a repo's `AGENTS.md` says otherwise.
Writes, migrations, deletes, and mutating Executor ops still belong to the user.

## Standards

Code:
- **Comments & suppressions:** Match the surrounding codebase's comment density and idiom. Delete
  diff narration and commented-out code. Remove correctness-hiding `eslint-disable`, `@ts-ignore`,
  and `@ts-expect-error` suppressions by fixing the root cause or encoding invariants in types or
  tests (keep style-only suppressions only when the repo uses them).
- **Tests:** Assert what a caller can observe (return value, error type, state read back, request
  sent). Take expected values from the requirement. Run real code and fake only what cannot run
  locally.
- **Faults:** Fix a fault at the first place the code went wrong. Add a guard, retry, or default
  only where the state it handles is legitimate.
- **Shape:** Parse outside data (JSON, env, database rows, CLI args) once at the boundary into a
  named type. Keep one flag where two would have to agree, compute derived values instead of
  storing duplicates, and inline single-caller wrappers.

Writing (PR body, commit messages, comments, final report):
- One idea per sentence, active voice, everyday words, no filler or hype.
- Use exact code names for files, symbols, flags, and commands; one name per thing.
- Give the mechanism or number in place of an adjective ("a column rename fails the build").
- Sentence-case headings. Commit subject and PR title: `type(scope): subject`.

## Finishing

<!-- if:local -->
Add one dated line to `~/.sdlc/prd/<slug>/prd.md`'s Log (skip for a brief): the task id, the
PR link and head SHA, or why the build stopped. Then end with one of:
- The PR link, head SHA, check result lines, and the next command: `/sdlc-verify <slug> <task id>`
  (or `/sdlc-verify <PR>` for a brief; for trivial docs/copy/lint tweaks with green CI,
  `/sdlc-review close <slug>`).
- Why the build failed, with the output that shows it.
- The question you are waiting on.
<!-- endif -->
<!-- if:devin -->
When run standalone (not dispatched by Aristotle or K2), add one dated line to the PRD's Log with
`tools.prd.appendLog` (skip for a brief): the task id, PR link, head SHA, and verdict. When dispatched by Aristotle or K2, return these
fields so that bot records the canonical phase Log line without racing parallel workers:
- **Verdict:** `done` | `blocked`
- **PR:** `<PR URL> @ <head SHA>`
- **Session:** `<child session URL>`
- **Checks:** exact commands run and their result lines
- **Summary:** 2 lines max (mid-build PRD updates, `Unsure` choices, or blocking question +
  recommended default if `blocked`)
- **Harness friction (optional):** missing env/secrets, broken MCP, stale verify skill, slow/flaky
  CI, or ambiguous skill instruction — omit if none
<!-- endif -->
