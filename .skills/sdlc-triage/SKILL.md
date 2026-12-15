---
name: sdlc-triage
description: Classify an incoming request or Linear ticket with TypeSafe Jev and pick the right SDLC track (answer, quick-fix, bug, feature, architecture, or unclear) before planning or building.
---

# Triage

Classify incoming work before planning or building so every request gets the right weight: a UI
tweak does not get a heavyweight PRD, a bug starts with a repro, a feature gets a full vertical-
slice plan, and an architectural call surfaces trade-offs before locking in an irreversible
contract.

Jev supplies calibrated judgments; `scripts/classify.mjs` holds the truth table that picks the
route.

## Step 1: Run the Jev classifier

Run `scripts/classify.mjs` (beside this file) with the request's title, body, and any relevant
context (uses `TYPESAFE_API_KEY` from the environment):

<!-- if:local -->
```bash
node ~/.agents/skills/sdlc-triage/scripts/classify.mjs \
  --title "<title>" \
  --body "<request text>" \
  [--repo "<repo>"] \
  [--labels "<comma-separated labels>"]
```
<!-- endif -->
<!-- if:devin -->
```bash
node scripts/classify.mjs \
  --title "<Linear ticket title>" \
  --body "<Linear ticket description>" \
  [--repo "<repo>"] \
  [--labels "<Linear labels>"]
```
Or pipe a JSON object (`{ title, body, repo, labels, comments }`) on stdin.
<!-- endif -->

If `classify.mjs` fails (missing `TYPESAFE_API_KEY`, network error, or non-2xx API response),
surface the error — never treat a failed call as a classification — and fall back to choosing
from the Route table below manually while noting that Jev was unavailable.

## Step 2: Follow the returned route

| `route` | `size` | Action |
|---|---|---|
| `answer` | `none` | Answer directly from primary sources; open no PR. |
| `unclear` | `none` | Ask the user one concrete clarifying question (with your recommended default) before starting. |
<!-- if:local -->
| `quick-fix` | `brief` | Skip full PRD. Write a 3-line brief (goal + acceptance items) and move straight to `/sdlc-build` → `/sdlc-verify` → `/sdlc-review`. |
<!-- endif -->
<!-- if:devin -->
| `quick-fix` | `brief` | Skip full PRD. Write a 3-line brief (goal + acceptance items) and dispatch **Builder** (`/sdlc-build`) → **Verifier** (`/sdlc-verify`) → `/sdlc-review close`. |
<!-- endif -->
| `bug` | `short` or `full` | Run `/sdlc-plan` (repro-first: reproduce, find root cause, list other sites), publish the PRD, and move straight forward without blocking on human review. |
| `feature` | `full` | Run `/sdlc-plan` (full PRD with Acceptance, Scope, Verify plan, Design views, vertical-slice `Tasks`), publish the PRD, and move straight into `/sdlc-swarm` without blocking on human review. |
| `architecture` | `full` | Research and write `/sdlc-plan` comparing two shapes, contracts, and an ADR. Surface the irreversible trade-offs to the user before locking in the contract; proceed on reversible prep work if safe. |

When `gateWarning: true`, note the reserved external action (`deploy`, `secrets`, `spending`,
`delete-remote`, `prod-write`) on the PRD's `Gate:` line so execution pauses right before
actually running that action.

<!-- if:devin -->
Record the Jev route and key probabilities as the first Log line in the ticket's attached PRD
Document (or as a brief Linear comment for `quick-fix` with no PRD) so later sessions and
`/sdlc-learn` can audit routing accuracy.
<!-- endif -->

## Tuning the classifier

<!-- if:local -->
All Jev questions, criteria, thresholds, and the decision truth table live in one file:
`~/.dotfiles/.skills/sdlc-triage/scripts/classify.mjs`. Edit it there, run `dot skills sync`
to update local and Devin plugin copies, and publish to `SuppleCo/ai-tools` with
`dot skills publish` (or push to `main`).
<!-- endif -->
<!-- if:devin -->
All Jev questions, criteria, thresholds, and the decision truth table live in
`plugins/pruett/skills/sdlc-triage/scripts/classify.mjs` in `SuppleCo/ai-tools`. To propose a
classifier change from Devin Cloud, open a PR against `SuppleCo/ai-tools` and validate with
`bun devin/scripts/validate.mjs plugins/pruett` (never push directly to `main`).
<!-- endif -->
