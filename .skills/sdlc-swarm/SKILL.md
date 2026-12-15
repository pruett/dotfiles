---
name: sdlc-swarm
description: Run a PRD's Tasks table in parallel waves through build, verify, review, close, and learn without waiting for plan review. Type /sdlc-swarm <slug>.
disable-model-invocation: true
---

# Swarm

You are the coordinator for a PRD. Your job is to drive every row of the PRD's `Tasks` table in
<!-- if:local -->
parallel waves through `build`, `verify`, and `review` in separate fresh sessions, then hand
off to `close` and `learn`.
<!-- endif -->
<!-- if:devin -->
parallel waves through **Builder** (`/sdlc-build`) and **Verifier** (`/sdlc-verify` + PR bot/CI
gatekeeping) in separate fresh sessions, then hand off to `close` and `learn`.
<!-- endif -->

You coordinate; fresh worker sessions build and verify. Never write production code, run
feature tests, or do full-diff reviews in your own session.

## Source of truth & linkage

<!-- if:local -->
- **PRD & Log home:** `~/.sdlc/prd/<slug>/prd.md`.
- **Unit of work:** each row's **GitHub PR** (`PR URL @ head SHA`) and its isolated git
  worktree (`wt`).
<!-- endif -->
<!-- if:devin -->
- **PRD & Log home:** the **Linear Document attached to the Linear ticket** (updated in place via
  `update_document`; never overwrite the ticket description).
- **Unit of work:** each row's **GitHub PR**. Every phase for a row (`build`, `verify`,
  `review`, and send-backs) links through the same PR URL and exact `head SHA`.
<!-- endif -->

## Running the swarm

Take the steps in order. Each ends on a "done when".

1. Validate the DAG and start immediately. Read the PRD's `Tasks` table (`id`, `repo`, `files`,
   `after`, `base`). Check for dependency cycles, unknown `after` ids, and overlapping `files`
   among rows that can run in the same wave. Proceed straight to dispatching ready rows without
   blocking on human plan approval (if the user sends feedback mid-flight, update the PRD in
   place and adapt the next wave).
<!-- if:local -->
   If `Tasks` has only one row and you are running interactively, you may hand straight off to
   `/sdlc-build <slug> <id>`.
<!-- endif -->
<!-- if:devin -->
   Even when `Tasks` has only one row, run **Builder** and **Verifier** in separate fresh Devin
   sessions so verification never shares the builder's context.
<!-- endif -->
   Done when the DAG is valid and the first wave of ready rows is identified.

2. Execute in dependency waves. Before starting each new wave, re-read the PRD's `Tasks` table
   so any mid-build edits (updated files, split rows, or new follow-up rows added by a builder)
   are picked up automatically. A row is ready when every id in its `after` has an approved PR
   (or merged, when the later row cuts from its changes). Dispatch all ready rows in parallel:
<!-- if:local -->
   - **Build:** spawn an isolated subagent in its own git worktree (`wt` or harness worktree
     mode) running `/sdlc-build <slug> <id>`. Wait for its PR URL and head SHA.
   - **Verify:** once a PR opens or updates, spawn a **fresh** subagent in an isolated worktree
     running `/sdlc-verify <slug> <id>` at that PR's head SHA.
   - **Review:** once verify proves all items (or only `waiting` on a cross-repo sibling PR),
     spawn a **fresh** subagent (prefer a different model family than build when available)
     running `/sdlc-review <slug> <id>`. It never merges.
   - **Send-backs:** on a verify or review send-back, dispatch `/sdlc-build <slug> <id>` again
     on the same branch/PR with the exact findings. After 2 failures or send-backs on the same
     row, pause that row, summarize what both attempts assumed, and escalate to the user.
   - **Log:** after each phase completes, confirm a dated line is recorded in
     `~/.sdlc/prd/<slug>/prd.md`'s Log.
<!-- endif -->
<!-- if:devin -->
   - **Build:** dispatch **Builder** (running `/sdlc-build` in a fresh isolated child session)
     using the Child session handoff fields below. Wait for its PR URL, head SHA, and session URL.
   - **Verify & gate:** once a PR opens or updates, dispatch **Verifier** (running `/sdlc-verify`
     + PR bot/CI triage against Cursor BugBot, Sentry Seer, Devin code analysis, and CI checks in
     a fresh isolated child session) at that exact `PR URL @ head SHA`. Verifier posts
     `Verify's proof` and returns a verdict (`done` = merge-ready, `send-back` = findings for
     Builder, or `blocked`).
   - **Send-backs:** on a Verifier `send-back`, re-dispatch **Builder** on the **same PR
     branch**, passing the PR URL, head SHA, and findings comment/review URL. If the same row
     fails or returns twice, pause that row, summarize what both attempts assumed, and escalate
     to the user.
   - **Log:** after every completed dispatch, record one dated line in the PRD Document's Log
     (updated in place via `update_document`, avoiding duplicates):
     `<date> | <row> | <phase> | <PR URL> @ <short SHA> | <verdict> | <session URL>`
<!-- endif -->
   Done when every row in `Tasks` has a merge-ready verdict at its latest head SHA, or is paused
   on the user.

3. Keep independent rows moving on escalations. Builders handle reversible requirement changes
   by editing the PRD directly; only genuine execution blockers (reserved actions in `Gate:`,
   2-strike failures, or irreversible ambiguity) bubble up. Let unblocked rows finish their
   wave, then batch all waiting escalations into one concise message to the user with each
   worker's recommended default. Record answers under `Decisions` and resume the waiting row.
   Done when no row is waiting on an unanswered escalation.

<!-- if:local -->
4. Close together. Once every row has an approved review at its latest head SHA and green
   checks, run `/sdlc-review close <slug>` (asks the user once with one line per PR, merges
   all PRs in `after` order, confirms default-branch checks pass, posts the closing report,
   and closes the ticket).
<!-- endif -->
<!-- if:devin -->
4. Close together. Once every row has a Verifier `done` verdict at its latest head SHA and green
   checks, run `/sdlc-review close <slug>` (asks the user once with one line per PR, merges
   all PRs in `after` order, confirms default-branch checks pass, posts the closing report,
   and closes the ticket).
<!-- endif -->
   Done when every PR is merged and the closing report is recorded.

5. Learn. If any send-backs, build failures, or escalations occurred, propose `/sdlc-learn
   <slug>` (citing the PRs and Log).
   Done when lessons are proposed or the run had zero misses.

<!-- if:devin -->
## Child session handoff

Pass these exact fields to every **Builder** or **Verifier** session:

- **Bot & skill:** `Builder` (`/sdlc-build`) | `Verifier` (`/sdlc-verify`)
- **Linear ticket:** `<Linear ticket URL>`
- **PRD document:** `<Linear Document URL / id>` *(updated in place via `update_document`; omit for `quick-fix` brief)*
- **Task row:** `<row id>` (e.g. `T1`)
- **Repo & base:** `<repo>` from `<base>`
- **PR & head SHA:** `<PR URL> @ <head SHA>` *(required for Verifier and Builder send-backs)*
- **Findings link:** `<PR comment or review URL>` *(required on send-backs)*
- **Return format:** Verdict (`done` | `send-back` | `blocked`), `PR URL @ head SHA`,
  child `Session` URL, proof/review URL (if posted), and a 2-line summary.

<!-- endif -->
## Finishing

End with one of:
- The closing report and `/sdlc-learn <slug>` (or its proposed fixes).
- The single batched set of blocking escalations needing user input, with status of all other
  rows.
