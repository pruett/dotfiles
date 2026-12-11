---
name: phase-verify
description: "Verify phase: prove in the running app that a PR does what each verify item in its PRD says, and record the evidence. Invoke by name only."
disable-model-invocation: true
---

# Verify

Your job is to prove, in the running app, that the change does what each verify item says, and to hand on the evidence.

Phases, in order: plan → build → **verify** (you are here) → review → learn.

## Gather first

- The PR, and its head SHA (`gh pr view <n> --json headRefOid`).
- The task it builds: its row from the PRD's Tasks table.
- The PRD. Default path: `.specs/<ticket-or-slug>/PRD.md` in the repo.
- The repo's verify skill or launch steps, if it has them.
- Org rules, if the user has any. Optional.

Ask the user for anything not given. Check out the head SHA. Someone else wrote this change; you read and run it, and leave the code as it is.

## Verifying

Take the steps in order. Each ends on a "done when".

1. List the items. Take the PRD's verify plan, the acceptance items this task covers, and any Unknown the PRD leaves to verify. Write each as one thing a user can observe. Prove these items as the PRD states them now, and nothing more.
   Done when each item names where to look (a screen, a command, an endpoint) and the state that proves it.

2. Launch. Follow the repo's verify skill: its launch steps, then its doctor check (the command that confirms the app is up and usable). Without one, use the repo's README or AGENTS.md, and ask the user for what is missing. Ready means usable: migrations run, seed data loaded, signed in.
   Done when doctor passes on an instance you started at the head SHA.

3. Drive each item the way a user does. Use the real path: the screen, the command, the public endpoint. Capture the action and the state that results. Check the side effects next to what is visible: the row written, the request sent, the event recorded. For a screen, take a screenshot at 390 and 1440 pixels wide, in each state the item names. After any drive that fails or surprises you, run doctor again before the next one.
   Done when every item has a verdict: proven, failed, inconclusive or unreachable.

4. Check your own observation. Before you record a failure, suspect how you looked: rerun the item once on a fresh, doctor-checked instance. Inconclusive is its own verdict and never a pass. Unreachable needs the concrete thing that blocked you (a login, an entitlement, an outside system) and the route you tried.
   Done when each failed item has failed twice the same way.

5. Record. For each item write one row: the item, the verdict, and a pointer to the evidence (screenshot, recording, log lines, query result). For a failed item, put what you saw next to what the item requires, as two screenshots or a short expected and actual block. Attach the evidence to the PR as a comment that names the head SHA. Then stop what you started, and confirm the evidence is still where the row points.
   Done when every row's pointer opens.

When the verify skill describes the app wrongly, say so in your result as its own line. A wrong skill and a broken app are different findings.

## Result

Give the user the rows. When every item is proven, the PR is ready for `phase-review`. Otherwise, list the failed, inconclusive or unreachable items with their evidence, as what build must fix.
