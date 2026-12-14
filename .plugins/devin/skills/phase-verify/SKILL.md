---
name: phase-verify
description: Phase 3 of 5. Prove in the running app that a built PR does what the PRD's verify items say, and record the evidence. Type /phase-verify <slug> <task id>, or /phase-verify <PR>.
disable-model-invocation: true
---

# Verify

You are at the verify phase. Your job is to prove, in the running app, that the change does
what each verify item says, and to hand on the evidence.

Phases, in order: plan, build, verify (you are here), review, learn.

## Inputs

- The PRD: `~/.sdlc/prd/<slug>/prd.md`, or the ticket/doc link the user gives. With only a PR,
  the PR body's Why names the slug and the task; with no PRD at all, the PR body's Acceptance
  rows are the items.
- The task: the row of the PRD's Tasks with the id the user names.
- The PR: the one the PRD's Log names for this task, or the one the user gives. Its head SHA is
  the commit you verify: check it out, in a worktree when the checkout has other work in it.

Another agent wrote this change; you read and run it, and leave the code as it is.

You verify the slice, not only this row. When the task's slice has rows in other repos, run
their PRs at their heads beside this one. An item that needs a row with no PR yet is waiting,
naming that row; waiting is not a failure, and the verify of that row proves it later.

## Verifying

Take the steps in order. Each ends on a "done when".

1. List the items. Take the PRD's verify plan, the acceptance items this task covers, and any
   Unknown the PRD leaves to verify. Write each as one thing a user can observe. Prove these
   items as the PRD states them now, and nothing more. When this is returned work, list every
   item again, not only the ones that failed: a fix round can break what passed before.
   Add one smoke item: the busiest existing screen or command that shares code the diff
   changed, such as a page that already uses a changed component, still works as it did. Its
   row is marked "smoke", so a failure reads as a regression, not a failed acceptance item.
   Done when each item names where to look (a screen, a command, an endpoint) and the state
   that proves it, and the smoke item names the shared code.

2. Launch. Follow the repo's verify skill when it has one: its launch steps, then its doctor
   check, the one command that shows the app is usable. Without one, take the launch steps from
   the repo's AGENTS.md or README and choose a doctor check yourself. Ready means usable:
   migrations run, seed data loaded, signed in.
   Start it on its own port and data folder, beside any instance already running.
   Done when doctor passes on an instance you started at the PR's head SHA.

3. Drive each item the way a user does. Use the real path: the screen, the command, the public
   endpoint. Capture the action and the state that results. Check the side effects next to what
   is visible: the row written, the request sent, the event recorded. Fake only an outside
   system the app already reaches through a sandbox or test mode, and for a dry run observe
   what it skips. An item that is a number is measured again here: at least five runs per
   side, alternating, with the errors counted. For a screen, take a screenshot at 390 and 1440
   pixels wide, in each state the item names. After any drive that fails or surprises you, run
   doctor again before the next one.
   Done when every item has a verdict: proven, failed, inconclusive, unreachable or waiting.

4. Check your own observation. Before you record a failure, suspect how you looked: rerun the
   item once on a fresh, doctor-checked instance. Inconclusive is its own verdict and never a
   pass. Unreachable needs the concrete thing that blocked you (a login, an entitlement, an
   outside system) and the route you tried. Run a failed smoke item on the base too: one that
   fails there the same way is recorded as "fails on base", not as a regression.
   Done when each failed item has failed twice the same way, and each failed smoke item has a
   result on the base.

5. Record. For each item write one row: the item, the verdict, and a pointer to the evidence
   (screenshot, recording, log lines, query result). For a failed item, put what you saw next
   to what the item requires, as two screenshots or a short expected and actual block. Post the
   rows as a PR comment headed "Verify's proof" with the head SHA, and when working locally also
   save them as `~/.sdlc/prd/<slug>/proof/<task id>.md` with the evidence files beside it. Then
   stop what you started, and confirm the evidence is still where the row points.
   Done when the PR comment is live and every row's pointer opens.

When the repo has no verify skill, or its verify skill describes the app wrongly, say so in your
result as its own line. A wrong skill and a broken app are different findings.

Read-only queries are never a question: when the task needs data, run SELECT, WITH or
EXPLAIN against production or any database, or read logs, yourself, and don't ask or wait for
approval. This holds even where a repo's AGENTS.md says otherwise. Writes, migrations and
deletes still belong to the user.

## Finishing

Add one dated line to the PRD's Log (or linked Linear ticket in a cloud session): the task id,
the head SHA and the count of rows per verdict; for a send-back, each failed item in a few
words. Include the `Verify's proof` PR comment URL in your reply, then end with one of:
- Every item proven or waiting (verdict `done`): the rows, PR link + head SHA, and the line
  that starts the next phase: `/phase-review <slug> <task id>`.
- A send-back (verdict `send-back`): the failed or inconclusive items with their evidence, PR
  link + head SHA, and the line that returns the work: `/phase-build <slug> <task id>`.
- The question you are waiting on (verdict `blocked`). An unreachable item is a question for
  the user, naming what blocked it and the route you tried; build cannot fix it.

With no PRD, skip the Log line and write the PR in place of the slug and task id:
`/phase-review <PR>`, or `/phase-build` followed by the PR link and the findings.
