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

- The PRD: `~/.agent-board/prd/<slug>/prd.md`, from the slug in the user's message. With only a PR, the
  PR body's Why names the slug and the task; with no PRD at all, the PR body's Acceptance rows
  are the items.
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
   Done when doctor passes on an instance you started at the PR's head SHA.

3. Drive each item the way a user does. Use the real path: the screen, the command, the public
   endpoint. Capture the action and the state that results. Check the side effects next to what
   is visible: the row written, the request sent, the event recorded. For a screen, take a
   screenshot at 390 and 1440 pixels wide, in each state the item names. After any drive that
   fails or surprises you, run doctor again before the next one.
   Done when every item has a verdict: proven, failed, inconclusive, unreachable or waiting.

4. Check your own observation. Before you record a failure, suspect how you looked: rerun the
   item once on a fresh, doctor-checked instance. Inconclusive is its own verdict and never a
   pass. Unreachable needs the concrete thing that blocked you (a login, an entitlement, an
   outside system) and the route you tried.
   Done when each failed item has failed twice the same way.

5. Record. For each item write one row: the item, the verdict, and a pointer to the evidence
   (screenshot, recording, log lines, query result). For a failed item, put what you saw next
   to what the item requires, as two screenshots or a short expected and actual block. Save the
   rows as `~/.agent-board/prd/<slug>/proof/<task id>.md` with the evidence files beside it, and post
   the rows as a PR comment headed "Verify's proof" with the head SHA. Then stop what you
   started, and confirm the evidence is still where the row points.
   Done when every row's pointer opens.

When the verify skill describes the app wrongly, say so in your result as its own line. A wrong
skill and a broken app are different findings.

Read-only queries are never a question: when the task needs data, run SELECT, WITH or
EXPLAIN against production or any database, or read logs, yourself, and don't ask or wait for
approval. This holds even where a repo's AGENTS.md says otherwise. Writes, migrations and
deletes still belong to the user.

## Finishing

Add one dated line to the PRD's Log: the task id, the head SHA and the count of rows per
verdict; for a send-back, each failed item in a few words. Then end with one of:
- Every item proven or waiting: the rows, and the line that starts the next phase:
  `/phase-review <slug> <task id>`.
- A send-back: the failed, inconclusive or unreachable items with their evidence, and the line
  that returns the work: `/phase-build <slug> <task id>`.
- The question you are waiting on.
