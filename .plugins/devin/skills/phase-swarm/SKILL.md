---
name: phase-swarm
description: Run a PRD's Tasks table in parallel waves through build, verify, review, close, and learn. Type /phase-swarm <slug>.
disable-model-invocation: true
---

# Swarm

You are the coordinator for a multi-task PRD. Your job is to drive every row of the PRD's
`Tasks` table in parallel waves through `build`, `verify`, and `review` using your harness's
native parallelism, then hand off to `close` and `learn`.

You coordinate; fresh worker agents build, verify, and review. Keep your own context clean by
delegating file edits, test runs, and full-diff reviews to workers.

## Inputs

- The PRD: `~/.sdlc/prd/<slug>/prd.md`, or the ticket/doc link the user gives.

## Running the swarm

Take the steps in order. Each ends on a "done when".

1. Validate the plan. Read the PRD's `Gate:`, `Decisions`, and `Tasks` table (`id`, `repo`,
   `files`, `after`, `base`). Check for dependency cycles, unknown `after` ids, and overlapping
   `files` among rows that can run in the same wave.
   - If `Gate:` names any reserved action (`deploy`, `secrets`, `spending`, `delete-remote`,
     `prod-write`) or a blocking decision is unsettled, present the gate/decisions once and
     wait for the user's go-ahead before dispatching any worker.
   - If `Tasks` has only one row, skip swarm overhead and run `/phase-build <slug> <id>`
     directly.
   Done when the DAG is valid and any Gate or blocking decision is approved.

2. Pick the dispatch channel for this environment:
   - Local harness (Claude Code, Codex, Antigravity): dispatch each worker as an isolated
     subagent in its own git worktree (`wt` or harness worktree mode), one worktree per row.
   - Cloud coordinator (Devin Cloud): launch one parallel cloud session per ready row (via
     Devin's session API or MCP), passing the PRD/ticket link, row id, and phase skill name.
   Done when you know how each worker will run in isolation without sharing a working tree.

3. Execute in dependency waves. A row is ready when every id in its `after` has passed `review`
   (or merged, when the row cuts from that row's changes). Dispatch all ready rows in parallel:
   - Build: launch a fresh worker with `phase-build`, the PRD path/link, and the row id. Wait
     for its PR URL and head SHA.
   - Verify: once a row opens a PR, launch a fresh worker with `phase-verify`, the PRD
     path/link, row id, PR URL, and head SHA.
   - Review: once verify proves all items (or only `waiting` on a cross-repo sibling PR), launch
     a fresh worker with `phase-review` (prefer a different model family than the builder when
     available).
   - Send-backs: on a verify or review send-back, dispatch `phase-build` again for that row
     with the exact findings, on the same branch/PR. If the same row fails or returns twice,
     pause that row, record what both attempts assumed, and escalate to the user.
   - Log: after each phase completes, append one dated line to the PRD's Log (or linked ticket)
     with row id, phase, PR/SHA, and verdict so an interrupted swarm can resume cleanly.
   Done when every row in `Tasks` has an approved review verdict, or is paused on the user.

4. Keep independent rows moving on questions. When one row asks a blocking question, let
   unblocked rows finish their wave, then present all waiting questions to the user in one
   concise message (each with the worker's default). Record each answer in `Decisions` and
   resume the waiting row.
   Done when no row is waiting on an unanswered question.

5. Close together. Once every row has passed `review`, run `/phase-review close <slug>` (asks
   the user once, merges all PRs in `after` order, checks the default branch, cleans worktrees,
   writes the closing report).
   Done when every PR is merged and the closing report is recorded.

6. Learn. If any send-backs, build failures, or questions occurred, run `/phase-learn <slug>`
   (or propose the line for the user to run).
   Done when lessons are proposed or the run had zero misses.

## Finishing

End with one of:
- The closing report and `/phase-learn <slug>` (or its proposed fixes).
- The single batched set of blocking questions or escalations needing user input, with status
  of all other rows.
