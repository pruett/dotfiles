---
name: sdlc-triage
description: Classify an incoming request or Linear ticket with TypeSafe Jev and pick an SDLC track. Type /sdlc-triage <request>.
<!-- if:local -->
disable-model-invocation: true
<!-- endif -->
---

# Triage

Classify incoming work before planning or building so every request gets the right weight: a UI
tweak does not get a heavyweight PRD, a bug starts with a repro, a feature gets a full vertical-
slice plan, and an architectural call surfaces trade-offs before locking in an irreversible
contract.

Jev supplies calibrated advisory judgments; `scripts/classify.mjs` holds the truth table that
recommends a route.

## Run the Jev classifier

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
Devin bot Secrets are not in the environment: bind `secret:personal:TYPESAFE_API_KEY` into the
command's exec env as `TYPESAFE_API_KEY` (strip any trailing newline) before running it.
<!-- endif -->

If `classify.mjs` fails (missing `TYPESAFE_API_KEY`, network error, or non-2xx API response),
surface the error — never treat a failed call as a classification — and fall back to choosing
from the Route table below manually while noting that Jev was unavailable.

## Pick the route (Jev is advisory)

Jev's returned route is **advisory**, not binding. When scope or risk is unclear from the ticket
text alone, inspect the target repo first. If actual scope or risk differs from Jev's route (for
example, a "small tweak" touches auth/migrations, or a "feature" is a 5-line copy edit), override
the route and log both Jev's output and the one-line override reason so `/sdlc-learn` can
calibrate the classifier.

| `route` | `size` | Action |
|---|---|---|
| `answer` | `none` | Answer directly from primary sources; open no PR. |
| `unclear` | `none` | Ask the user one concrete clarifying question (with your recommended default) before starting. |
<!-- if:local -->
| `quick-fix` | `brief` | Skip full PRD. Write a 3-line brief (goal + acceptance items) and move straight to `/sdlc-build` → `/sdlc-verify` (or straight to `/sdlc-review close` for trivial docs/copy/lint tweaks with green CI; add `/sdlc-review` only when independent adversarial review is wanted). |
<!-- endif -->
<!-- if:devin -->
| `quick-fix` | `brief` | Skip full PRD. Write a 3-line brief (goal + acceptance items) and dispatch **Builder** (`/sdlc-build`). For trivial/low-risk changes (docs, copy, lint/test-only tweaks) with green Builder checks, CI, and PR bots, go straight to `/sdlc-review close`; otherwise dispatch **Verifier** (`/sdlc-verify`) before `/sdlc-review close`. |
<!-- endif -->
| `bug` | `short` or `full` | Run `/sdlc-plan` (repro-first: reproduce, find root cause, list other sites), publish the PRD, and move straight forward without blocking on human review. |
| `feature` | `full` | Run `/sdlc-plan` (full PRD with Acceptance, Scope, Verify plan, Design, vertical-slice `Tasks`), publish the PRD, and move straight into `/sdlc-swarm` without blocking on human review. |
| `architecture` | `full` | Research and write `/sdlc-plan` comparing two shapes, contracts, and an ADR. Surface the irreversible trade-offs to the user before locking in the contract; proceed on reversible prep work if safe. |

When `gateWarning: true`, note the reserved external action (`deploy`, `secrets`, `spending`,
`delete-remote`, `prod-write`) on the PRD's `Gate:` line so execution pauses right before
actually running that action.

<!-- if:devin -->
Record the Jev route, key probabilities, and any override reason as the first Log line of the
ticket's PRD (`tools.prd.appendLog`; or as a brief Linear comment for `quick-fix` with no PRD) so
later sessions and `/sdlc-learn` can audit routing accuracy.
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
`.skills/sdlc-triage/scripts/classify.mjs` in `pruett/dotfiles`. To propose a classifier change
from Devin Cloud, read it with `tools.fleet.readSource({ path:
".skills/sdlc-triage/scripts/classify.mjs" })` and open a PR with
`tools.fleet.proposeChange` (update `.skills/sdlc-triage/scripts/classify.test.mjs` in the
same call when adding test cases). CI renders the synced copies onto the PR branch; never merge it
yourself.
<!-- endif -->
