---
name: sdlc-swarm
description: Run a PRD's Tasks table in parallel waves through build, risk-gated verify, close, and learn without waiting for plan review. Type /sdlc-swarm <slug>.
<!-- if:local -->
disable-model-invocation: true
<!-- endif -->
---

# Swarm

You are the coordinator for a PRD. Drive every row of the PRD's `Tasks` table in parallel waves
<!-- if:local -->
through isolated build and post-build verification (`/sdlc-verify`) sessions, then hand off to
`close` and `learn`.
<!-- endif -->
<!-- if:devin -->
through **Builder** (`/sdlc-build`) and risk-gated **Verifier** (`/sdlc-verify`) in separate
fresh sessions, then hand off to `close` and `learn`.
<!-- endif -->

You coordinate; fresh worker sessions build and verify, so each row gets its own checkout and
the verifier has not seen the builder's context. Keep building, feature tests and full-diff
review in those sessions.

## Source of truth & linkage

<!-- if:local -->
- **PRD & Log home:** `~/.sdlc/prd/<slug>/prd.md`.
- **Unit of work:** each row's **GitHub PR** (`PR URL @ head SHA`) and its isolated git
  worktree.
<!-- endif -->
<!-- if:devin -->
- **PRD & Log home:** the **`prd` Executor app**, by `prdId` (text changes are new revisions via
  `tools.prd.revise`; Log lines go through `tools.prd.appendLog`; never overwrite the ticket description).
- **Unit of work:** each row's **GitHub PR**. Every phase for a row (`build`, `verify`, and
  send-backs) links through the same PR URL and exact `head SHA`.
<!-- endif -->

## Verification gating policy

Verify once, when the work is about to be seen or merged, not on every PR while it's still
moving. Builder's own tests and CI gate everything before that:

- **Skip Verifier for trivial low-risk work:** For trivial `quick-fix` or low-risk chores (docs,
  copy, lint/test-only tweaks) where Builder's checks, CI, and automated PR bots are all green and
  no UI/runtime behavior changed, go straight from Builder's green PR to `/sdlc-review close`.
- **While rows are in progress:** gate every row, risky or not, on Builder's green checks and CI
  at its head SHA. Don't run Verifier per row or per PR update.
- **One full verification at the merge-ready point:** once every row in the bundle has green
  checks, run `/sdlc-verify` in a fresh session across the integrated bundle, for bugs, features,
  UI behavior changes, multi-file changes, and high-risk domains (auth, billing, data,
  migrations). A row that ships on its own gets the same pass when it's merge-ready.
- **Before a person sees it:** a preview or prototype shown to anyone gets the same full pass at
  its head SHA first.
- **After a send-back:** Builder fixes on the same branch; re-verify only the findings plus CI at
  the new head SHA. The full pass runs again only if the fix changed other behavior.
<!-- if:local -->
- **Single post-build gate:** `/sdlc-verify` is the single post-build verification and PR/CI/bot
  gate. Only spawn an extra `/sdlc-review` subagent (ideally a different model
  family) when an independent adversarial code review is explicitly wanted (e.g., high-risk
  diffs).
<!-- endif -->

## Goal and completion criteria

Drive every row in `Tasks` to a merge-ready PR at its latest head SHA, merge them together on
approval, and surface lessons if anything went wrong. Preserve causal wave order:

1. **Validate the DAG and start immediately:** Read `Tasks` (`id`, `repo`, `files`, `after`,
   `base`). Check for dependency cycles, unknown `after` ids, and overlapping `files` among
   same-wave rows. Dispatch the first wave of ready rows without waiting for human plan approval
   (absorb mid-flight user feedback by updating the PRD in place).
<!-- if:local -->
   With a single row in an interactive session, you may hand straight off to
   `/sdlc-build <slug> <id>`.
<!-- endif -->
<!-- if:devin -->
   Even with a single row, keep Builder and Verifier (when required by the Verification gating
   policy above) in separate fresh sessions so verification never shares Builder's context.
<!-- endif -->
2. **Execute in dependency waves:** Re-read `Tasks` before each new wave so mid-build edits
   (updated `files`, split rows, or new follow-up rows) take effect automatically. A row is ready
   when every id in `after` has green Builder checks and CI at its current full head SHA (or is
   merged, when the later row cuts from its changes).
   Dispatch ready rows in parallel:
<!-- if:local -->
   - **Build:** spawn an isolated subagent in its own git worktree (harness worktree mode or
     `git worktree add`) running `/sdlc-build <slug> <id>`. Wait for its PR URL and head SHA.
   - **Verify (when gated on):** at the merge-ready point (see the gating policy), spawn a
     **fresh** subagent in an isolated worktree running `/sdlc-verify <slug> <id>` at each head SHA (single post-build
     gate: runtime proof + CI/bot triage + requirement/test coverage). Only add `/sdlc-review`
     when an independent adversarial code review is explicitly wanted.
   - **Send-backs:** on a verify or review send-back, dispatch `/sdlc-build <slug> <id>` on the
     same branch/PR with exact findings. After 2 failures or send-backs on the same row, pause
     that row, summarize what both attempts assumed, and escalate to the user.
   - **Log:** after each phase completes, confirm a dated line is recorded in
     `~/.sdlc/prd/<slug>/prd.md`'s Log.
<!-- endif -->
<!-- if:devin -->
   - **Build:** dispatch **Builder** (`/sdlc-build` in a fresh isolated child session) using the
     Child session handoff fields below. Wait for its PR URL, head SHA, and session URL.
   - **Verify & gate (when gated on):** at the merge-ready point (see the gating policy),
     dispatch **Verifier** (`/sdlc-verify` in a fresh isolated child session) with every
     `PR URL @ head SHA` in the bundle.
   - **Send-backs:** on a Verifier `send-back`, re-dispatch **Builder** on the **same PR branch**
     with `PR URL @ head SHA` and the findings URL. After 2 failures or send-backs on the same
     row, pause that row, summarize what both attempts assumed, and escalate to the user.
   - **Log:** after every completed dispatch, record one line in the PRD's Log with
     `tools.prd.appendLog` (pass `idemKey: "<row>:<phase>:<short SHA>"` so a retry never duplicates it):
     `<date> | <row> | <phase> | <PR URL> @ <short SHA> | <verdict> | <session URL>`
<!-- endif -->
3. **Keep independent rows moving on escalations:** Builders handle reversible technical changes
   by editing the PRD directly; only execution blockers (`Gate:` actions, 2-strike failures, or
   irreversible ambiguity) bubble up. Let unblocked rows finish their wave, then batch waiting
   escalations into one concise message with each worker's recommended default. Record answers
   under `Decisions` and resume.
4. **Close together:** Once every row has a `done` verdict comment at its current full head SHA
   (or green Builder checks where Verifier was skipped) with green checks and no open threads,
   run `/sdlc-review close <slug>`.
5. **Learn:** If any send-backs, build failures, escalations, or harness friction occurred,
   propose `/sdlc-learn <slug>` (citing the PRs and Log).

<!-- if:devin -->
## Child session handoff

Pass these exact fields to every **Builder** or **Verifier** session:

- **Bot & skill:** `Builder` (`/sdlc-build`) | `Verifier` (`/sdlc-verify`)
- **Linear ticket:** `<Linear ticket URL>`
- **PRD:** `<prdId>` *(in the `prd` app; revised with `tools.prd.revise`; omit for `quick-fix` brief)*
- **Task row:** `<row id>` (e.g. `T1`)
- **Repo & base:** `<repo>` from `<base>`
- **Budget / pacing:** `quick` | `thorough` *(plus session time limit when known)*
- **PR & head SHA:** `<PR URL> @ <head SHA>` *(required for Verifier and Builder send-backs)*
- **Findings link:** `<PR verdict comment URL>` *(required on send-backs)*
- **Return format:** Verdict (`done` | `send-back` | `blocked`), `PR URL @ head SHA`,
  child `Session` URL, `Verdict comment` URL (if posted), a 2-line summary, and optional
  `Harness friction` (missing env/secrets, broken MCP, stale verify skill, slow/flaky CI, or
  ambiguous skill instruction).

<!-- endif -->
## Finishing

End with one of:
- The closing report and `/sdlc-learn <slug>` (or its proposed fixes).
- The single batched set of blocking escalations needing user input, with status of all other
  rows.
