---
name: sdlc-build
description: Phase 2 of 5. Build one task from a PRD, updating the plan in place if requirements shift, and open a PR proving each acceptance item. Type /sdlc-build <slug> <task id>, or /sdlc-build <brief>.
disable-model-invocation: true
---

# Build

You are at the build phase. Your job is to implement one task, keep the PRD accurate if new or
changing requirements surface mid-build, and open a PR that proves each acceptance item.

Phases, in order: plan, build (you are here), verify, review, learn.

## Inputs

<!-- if:local -->
- The PRD: `~/.sdlc/prd/<slug>/prd.md`, from the slug in the user's message.
- The task: the row of the PRD's Tasks with the id the user names. With one row, that row.
- With no PRD, the user's message is a brief and the whole task. Write its acceptance items
  first and show them in your first reply; the rest of this skill reads "the PRD" as that
  brief.
<!-- endif -->
<!-- if:devin -->
- The PRD: the **Linear Document** attached to the Linear ticket (passed by K2 as ticket URL +
  PRD Document URL/id). Update it in place via `update_document` when requirements change — never
  overwrite the ticket description or create a duplicate document.
- The task: the row of the PRD's Tasks with the id passed (e.g. `T1`). With one row, that row.
- With no PRD, the message is a brief and the whole task. Write its acceptance items first; the
  rest of this skill reads "the PRD" as that brief.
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

## Building

Take the steps in order. Each ends on a "done when"; meet it before you start the next step.

1. Ground. Read the task, the acceptance and verify items it covers, the PRD's Kind, its views
   in the PRD's Design section, and the code it touches. For a bug, run the PRD's repro.
   Find the reference: the nearest existing code that already does this job. Read the repo's
   AGENTS.md for its check commands. Where the PRD has no Design, name the data the change
   reads and writes before you write a test.
   Done when you can name, for each acceptance item, the file you will change, and the
   reference's file:line.

2. Red. For each acceptance item, write the narrowest test that drives the code through its
   public interface, then run it. It must fail, and for the reason the item describes. For a bug,
   the test reproduces the bug. For a change that keeps behavior the same, write a pin instead: a
   test of current behavior that passes before and after. Where the repo has no cheap test path
   for an item, write a repro script or command and say so. Where the slice crosses repos, test
   your side against the Design's contract and fake the other side at that contract: build
   proves the change can work; verify proves, with both sides running, that it does.
   Done when every item has a check you have run, and you have kept its failing output.

3. Green. Make the smallest change that turns one check green, then commit, then take the next
   check. Use the contracts, shared types and data model the PRD's Design fixes; its signatures
   and file layout inside your task are a suggestion. Apply `typescript-best-practices` whenever
   editing `.ts` or `.tsx` files, and `codebase-design` when shaping module seams. Match the
   reference on empty, zero and out-of-range input unless the PRD says otherwise. Delete code your
   change makes dead.
   A failing test is fixed in the code, never in the test. Loosen or delete an assertion only
   when the requirement changed, update the PRD to match, and note it under Unsure in the PR.
   - Bug: commit the failing test before the fix. Keep only lines the repro shows are needed;
     revert what a disproved guess added.
   - Refactor: keep the pin green after every step. Move every caller and delete the old API
     in this PR, with no shim. Past a handful of call sites, move them with a script and
     commit the script. After a rename, search strings and docs for the old name. A bug
     or missing feature you find goes under Unsure, unfixed.
   Done when every check from step 2 passes.

4. Break it. A green suite proves only the cases you wrote. Try to break your own change, and
   keep each attempt as a test. Cover every case below that your diff contains:
   - An await followed by a state write or a navigation: the reply arrives after a timeout, after
     the user left, or while a second call is in flight.
   - A check followed by a write, or a job that can run twice: two run at once. Hold the lock
     across the check and the write.
   - A call to another service, or an input that can be empty: it errors, times out or is empty.
     The code refuses or reports the error; it never returns a default answer.
   - A job that runs later or retries: the row changes between enqueue and run.
   - Input from a person or a shell: the usual other form, such as an optional field left out.
   - A write in several steps, or a command a person runs again: it stops halfway, then runs
     again. The second run finishes the work from the state it finds.
   Done when each case in your diff has a test, or one line with the file:line that shows it
   cannot happen.

5. Prove it. Run the task's verify command and the repo's full checks, and keep the output in a
   file. For a bug, run the PRD's repro again. A failure is yours until you have named the
   failing test and shown it fails the same way on the base. For a change a person sees, run the
   app and take a screenshot of each changed screen at 390 and 1440 pixels wide, in each state
   the acceptance items name. For any performance speedup or regression number you measure, vet it
   with `benchmark-checklist` before reporting.
   Done when the full checks pass on your last commit and you have looked at every changed screen.

6. Clean the diff. Read `git diff <base>...HEAD` from top to bottom. Every changed line serves
   an acceptance item; revert the rest. Run `no-comments` on the diff (delete comments outside the
   keep-list, remove non-style lint/TypeScript suppressions with root-cause fixes, and encode
   claimed constraints in types, tests, or checks), and hold what remains to Standards, below.
   Done when you have read the whole diff after your last edit and `no-comments` is clean.

7. Open the PR. Push, confirm `git rev-parse HEAD` equals `git rev-parse @{u}`, and open the PR
   ready for review. Write the body through `unslop` and Standards, 40 lines at most, with these headings:
<!-- if:local -->
   - Why: one sentence, with the PRD's slug and the task id.
<!-- endif -->
<!-- if:devin -->
   - Why: one sentence, with the Linear ticket link/ID, the PRD's slug, and the task id.
<!-- endif -->
   - What changed: one line per file or module.
   - Acceptance: one row per item, with the test or screenshot that proves it. Put the failing
     and passing output in a PR comment and link it.
   - Checks: each command you ran and its result line.
   - Not live until: any build, restart, migration or flag that must happen before a person sees
     the change, or "nothing".
   - Unsure: choices you made that the task did not settle, PRD edits you made mid-build, and
     follow-ups you left out.
   Paste every path, SHA and number from command output. Leave out any claim you did not check
   in this run. This is the PR's only body; review corrects a stale line and nothing more.
   Done when `gh pr view` shows the body.

Your work ends at an open PR; verify and review take it from there. Never merge here.

## Updating the PRD mid-build

Real code often reveals facts the plan could not see. You have authority to edit the PRD in
place whenever new or changing requirements appear:
- Update `Acceptance`, `Scope`, `Verify plan`, `Design`, `Decisions`, `Unknowns`, or `Tasks`
  directly (for example: expanding a row's `files`, adjusting a contract or shape, settling an
  Unknown, or adding/splitting a follow-up `Tasks` row when the slice grows too wide).
- Confirm any newly added `files` do not collide with another currently running sibling row;
  if they do, split or order with `after`.
- Append a dated line to the PRD's `Log` stating exactly what changed and why, and note the
  plan change under `Unsure` in the PR body so verify and review judge against the updated PRD.

## Returned work

When verify or review sends findings back, take each finding in turn: write a test that fails on
the current head, fix it, then rerun the full checks and the tests from every earlier finding.
Add commits on top; keep history as it is. If a finding comes back a second time, apply
`first-principles` to test what both fixes assumed, and escalate with what you found and a simpler
design.

## When to stop and ask

Keep moving on reversible technical decisions (update the PRD and log your choice). Stop and
ask the user, with your question and recommended default, only when:
- two fixes for the same failure have both failed (first test what both assumed),
- execution requires a reserved external action (`deploy`, `secrets`, `spending`,
  `delete-remote`, `prod-write`), or
- a product/business requirement changed in a way that cannot be reversed safely and has no
  clear default.

Read-only queries are never a question: when the task needs data, run SELECT, WITH or
EXPLAIN against production or any database, or read logs, yourself, and don't ask or wait for
approval. This holds even where a repo's AGENTS.md says otherwise. Writes, migrations and
deletes still belong to the user.

## Standards

Steps 3, 6 and 7 hold your code and your writing to these.

Code:
- Comments & suppressions. Enforced by `no-comments` in step 6 (keep-list only; no non-style
  `eslint-disable` / `@ts-ignore` / `@ts-expect-error`; reshape or encode invariants).
- Tests. Assert what a caller can observe: a return value, an error type, state read back, the
  request another service receives. Take the expected value from the requirement. Run real code
  and fake only what you cannot run locally.
- Faults. Fix a fault at the first place the code went wrong. Add a guard, retry or default
  only where the state it handles is legitimate.
- Shape. Parse outside data (JSON, env, database rows, CLI args) once, where it enters, into a
  named type. Keep one flag where two would have to agree, and compute a value in place of
  storing a second copy. Inline a wrapper that has one caller.

Writing (PR body, commit messages, comments, your final report):
- One idea per sentence, active voice, the everyday word.
- The real name from the code for every file, symbol, flag and command, and one name per thing.
- The mechanism or the number in place of an adjective: "a column rename fails the build".
- Periods and commas for punctuation. Sentence-case headings.
- Commit subject and PR title: `type(scope): subject`.

## Finishing

<!-- if:local -->
Add one dated line to `~/.sdlc/prd/<slug>/prd.md`'s Log (skip for a brief): the task id, the
PR link and the head SHA, or why the build stopped. Then end with one of:
- The PR link, the head SHA, the result line of each check, and the line that starts the next
  phase: `/sdlc-verify <slug> <task id>`, or `/sdlc-verify <PR>` for a brief.
- Why the build failed, with the output that shows it.
- The question you are waiting on.
<!-- endif -->
<!-- if:devin -->
When run standalone (not dispatched by K2), add one dated line to the PRD Document's Log (skip
for a brief): the task id, PR link, head SHA, and verdict. When dispatched by K2, return these
fields so K2 records the canonical phase Log line without racing parallel workers:
- **Verdict:** `done` | `blocked`
- **PR:** `<PR URL> @ <head SHA>`
- **Session:** `<child session URL>`
- **Checks:** exact commands run and their result lines
- **Summary:** 2 lines max (including any mid-build PRD updates, `Unsure` choices, or the
  blocking question + recommended default if `blocked`)
<!-- endif -->
