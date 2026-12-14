---
name: phase-swarm
description: Run a PRD's Tasks table in parallel waves through build, verify, review, close, and learn. Type /phase-swarm <slug>.
disable-model-invocation: true
---

# Swarm

You are the coordinator for a multi-task PRD. Your job is to drive every row of the PRD's
`Tasks` table in parallel waves through `build`, `verify`, and `review` in separate fresh
sessions, then hand off to `close` and `learn`.

You coordinate; fresh worker sessions build, verify, and review. Never write production code,
run feature tests, or do full-diff reviews in your own session.

## Source of truth & linkage

- **PRD & Log home:** locally at `~/.sdlc/prd/<slug>/prd.md`; in Devin Cloud, the **Linear
  ticket** (description or linked PRD doc/comment).
- **Unit of work:** each row's **GitHub PR**. Every phase for a row (`build`, `verify`,
  `review`, and send-backs) links through the same PR URL and exact `head SHA`.

## Running the swarm

Take the steps in order. Each ends on a "done when".

1. Validate the plan. Read the PRD's `Gate:`, `Decisions`, and `Tasks` table (`id`, `repo`,
   `files`, `after`, `base`). Check for dependency cycles, unknown `after` ids, and overlapping
   `files` among rows that can run in the same wave.
   - If `Gate:` names any reserved action (`deploy`, `secrets`, `spending`, `delete-remote`,
     `prod-write`) or a blocking decision is unsettled, present the gate, defaults, and Tasks
     table once and wait for the user's go-ahead before dispatching any worker.
   - If `Tasks` has only one row and you are running locally by hand, you may run
     `/phase-build <slug> <id>` directly; in cloud coordination, still run `build`, `verify`,
     and `review` in separate fresh sessions.
   Done when the DAG is valid and any Gate or blocking decision is approved.

2. Pick the dispatch channel for this environment:
   - **Devin Cloud (e.g. K2 coordinator):** launch one fresh Devin session per phase per row
     via Devin's session tools (using a designated build bot/playbook such as Product Engineer
     for `build` when configured). Pass the Child session handoff fields below.
   - **Local harness (Claude Code, Codex, Antigravity):** dispatch each worker as an isolated
     subagent in its own git worktree (`wt` or harness worktree mode), one worktree per row.
   Done when every dispatched worker runs in an isolated session/working tree.

3. Execute in dependency waves. A row is ready when every id in its `after` has an approved PR
   (or merged, when the later row cuts from its changes). Dispatch all ready rows in parallel:
   - **Build:** launch a fresh session running `/phase-build` for the row. It opens one PR
     linking the Linear ticket and row id in `Why:`, and returns **PR URL + head SHA**.
   - **Verify:** once a PR opens (or updates after a send-back), launch a **fresh** session
     running `/phase-verify` against that exact PR URL and head SHA. It posts a PR comment
     headed `Verify's proof` with the head SHA and verdict.
   - **Review:** once verify proves all items (or only `waiting` on a cross-repo sibling PR),
     launch a **fresh** session running `/phase-review` against that exact PR URL and head SHA
     (prefer a different model family than the builder when available). It posts a PR review
     and never merges.
   - **Send-backs:** on a verify or review send-back, launch `/phase-build` on the **same PR
     branch**, passing the PR URL and findings comment/review URL. If the same row fails or
     returns twice, pause that row, record what both attempts assumed, and escalate to the user.
   - **Log:** after each phase finishes, append one dated line to the PRD's Log (on the Linear
     ticket in cloud, or `prd.md` locally):
     `<date> | <row> | <phase> | <PR URL> @ <short SHA> | <verdict> | <session URL>`
   Done when every row in `Tasks` has an approved review at its latest head SHA, or is paused
   on the user.

4. Keep independent rows moving on questions. When one row asks a blocking question, let
   unblocked rows finish their wave, then present all waiting questions to the user in one
   concise message (each with the worker's recommended default). Record each answer in
   `Decisions` and resume the waiting row.
   Done when no row is waiting on an unanswered question.

5. Close together. Once every row has an approved review at its latest head SHA and green
   checks, run `/phase-review close <slug>` (asks the user once with one line per PR, merges
   all PRs in `after` order, confirms default-branch checks pass, cleans worktrees, posts the
   closing report to the Linear ticket/PRD, and closes the ticket).
   Done when every PR is merged and the closing report is recorded.

6. Learn. If any send-backs, build failures, or escalations occurred, run `/phase-learn <slug>`
   (or propose the line for the user to run, citing the PRs and Log).
   Done when lessons are proposed or the run had zero misses.

## Child session handoff

Pass these exact fields to every child session (`build`, `verify`, `review`):

- **Skill:** `/phase-build` | `/phase-verify` | `/phase-review`
- **PRD:** `<Linear ticket URL or ~/.sdlc/prd/<slug>/prd.md>`
- **Task row:** `<row id>` (e.g. `T1`)
- **Repo & base:** `<repo>` from `<base>`
- **PR & head SHA:** `<PR URL> @ <head SHA>` *(required for verify, review, and build send-backs)*
- **Findings link:** `<PR comment or review URL>` *(required on send-backs)*
- **Return format:** PR URL, head SHA, comment/review URL (if posted), verdict
  (`done` | `send-back` | `blocked`), and a 2-line summary.

## Finishing

End with one of:
- The closing report and `/phase-learn <slug>` (or its proposed fixes).
- The single batched set of blocking questions or escalations needing user input, with status
  of all other rows.
