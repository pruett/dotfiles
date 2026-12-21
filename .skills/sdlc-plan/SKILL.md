---
name: sdlc-plan
description: Phase 1 of 5. Turn a request into a PRD with a task plan and move straight into execution. Type /sdlc-plan <request>.
<!-- if:local -->
disable-model-invocation: true
<!-- endif -->
---

# Plan

Turn the request into a PRD (product requirements doc) with a task plan sized to the work,
publish it so the human can review or steer anytime, and move straight into execution without
blocking on human approval. Record defaults for open choices, and let build refine the PRD in
place if requirements shift or human feedback arrives.

Phases: plan (you are here), build, verify, review, learn.

## Inputs

- The request: the user's message or linked ticket, word for word.
- The slug: a short kebab-case name for this work. Use the one given, or choose one.
<!-- if:local -->
- The PRD's path: `~/.sdlc/prd/<slug>/prd.md`. When that file exists, this is a change to work
  under way: see Keeping the PRD current.
<!-- endif -->
<!-- if:devin -->
- The PRD's home: the **`prd` Executor app** (read the `prd` skill via `executor` first). It is
  the only copy: never keep the PRD in a Linear Document or the ticket description. Create it
  once with `tools.prd.create({ source: { kind: "native", markdown }, linearId, originThreadId, actor })`,
  then link its page (`https://prd.pruett-work.executor.website/<prdId>`) onto the Linear ticket
  once with `attachmentCreate`. The page always shows the latest revision, so the link never
  needs updating. Pass both the Linear ticket URL and the `prdId` to every downstream session.
  When `tools.prd.list({ linearId })` already returns a PRD for the ticket, revise that one: see
  Keeping the PRD current.
<!-- endif -->

## Goal and completion criteria

Produce a grounded, verifiable PRD that build and verify can execute without guessing. Work in
whatever order fits the problem, keeping strict order only where causality requires it:
**reproduce a bug before planning the fix**, and **fix shared contracts/types before slicing
tasks**.

A plan is complete when every applicable item below holds:

- **Goal & size:** One or two sentences stating what changes for the user (true under any
  implementation), plus the kind (`bug`, `feature`, `refactor`, `chore`) and size:
  - `brief`: one task with nothing to decide — skip the PRD and hand straight off to
    `/sdlc-build <brief>` with goal and acceptance items.
  - `short`: one slice in one repo with no new contract, type, or table.
  - `full`: anything else.
- **Primary-source research:** Every touched system (screen, endpoint, job, table, flag, event)
  is listed with `file:line` or URL citations from code, schema, recent commits/PRs, or vendor
  docs. Read fields in full, never a cut-off preview. When `executor` MCP is connected, check
  `tools.memory.search` (`scope: "repo"` / `"work"`) for non-obvious repo quirks, prior decisions,
  and org conventions. Read-only production queries (`SELECT`, `WITH`, `EXPLAIN`) and read-only
  Executor inspection tools (e.g. `tools.heroku.logs.recent`, `apps.info`) need no approval — run
  them when code alone does not explain observed data.
  For a **bug**, reproduce it first, cite the repro command and first faulty `file:line` in
  Research notes, and list every sibling site with the same fault (each becomes scope or a scope
  exclusion).
- **Glossary of terms & consistent domain terms:** Every PRD (short and full) includes a required
  `Glossary of terms` section defining any domain, product, internal, or technical terms (e.g.
  jargon, flags, states, acronyms) in plain words so a cold reader never has to guess. Use one
  canonical term per domain concept across all sections, matching the codebase and `GLOSSARY.md`
  if present; update `GLOSSARY.md` (no implementation details) when introducing or resolving new
  domain terms.
- **Checkable Acceptance, Scope, and Verify plan:** Each acceptance item names where to look
  (screen, command, endpoint) and the observable state that proves it. Test each rule against
  concrete edge cases (empty list, double click, signed-out user) so each becomes an acceptance
  item, scope exclusion, or decision. Speed items name the metric, measurement command, current
  baseline, and failure threshold. Full plans also include `Scope` (what may change, what must
  not, exclusions) and `Verify plan` (how verify drives each item in the running app; for a
  refactor, the command and baseline output saved beside the PRD).
- **Binding Design (full plans only):** Name shared data (contracts, shared types, table columns)
  before slicing tasks, designing boundaries from real call sites outward and deleting code the
  new shape makes dead. Prefer deep modules (small interfaces hiding complexity, one owner per
  piece of state, illegal states unrepresentable). Design is binding where tasks meet and a
  suggestion inside one task.
  - For **`architecture` or genuinely ambiguous designs**, sketch two shapes (each drawn as if
    the requirement had been there from the start), pick the one where each piece of state has one
    owner, and record the chosen and rejected shapes under `Decisions`. When a platform or library
    limit seems to block the cleanest architecture, verify the actual constraint from primary
    source or spec before designing a workaround. Routine full features with one clear shape can
    draw that shape directly.
  - Decisions that are hard to reverse, surprising to a later reader, and a real trade-off become
    a short ADR in `docs/adr/NNNN-slug.md` (context, decision, rejected alternative, consequences),
    written by the first slice that builds it.
- **No unexamined guesses:** Settle open technical questions with primary-source reads or a small
  throwaway spike outside the repo's source (cite output). Record remaining open choices under
  `Decisions` with a recommended default, what would change it, and whether it can be undone (or
  under `Unknowns` for build/verify). Build proceeds on defaults without blocking.
- **Vertical-slice Tasks:** Slice by user-observable behavior across every touched layer (never
  by layer alone — recut "the schema" or "all endpoints"). The first slice is the thinnest path
  connecting every layer; order the rest least-certain first. Every acceptance item belongs to a
  slice; each slice is one PR (one row per repo when cross-repo, synchronized by the contract in
  Design); rows running in parallel touch disjoint `files`; each row names its acceptance items,
  `after` dependencies, `base` branch, and `verify` command.
- **Saved:**
<!-- if:local -->
  Write the PRD from the template below to `~/.sdlc/prd/<slug>/prd.md`, using `unknown` where a
  section cannot be filled yet.
<!-- endif -->
<!-- if:devin -->
  Save the PRD from the template below with `tools.prd.create` (or, when the ticket already has
  a PRD, `tools.prd.revise` — never create a second PRD for one ticket), using `unknown` where a
  section cannot be filled yet. Leave the template's `Log` section out of the Markdown: Log
  lines go through `tools.prd.appendLog({ prdId, line, actor, idemKey })`.
<!-- endif -->

## Gates

Record reserved external actions on the PRD's `Gate:` line so execution stops right before
running one:
- `deploy`: release to production
- `secrets`: create, read, or change a secret or credential
- `spending`: anything that costs money
- `delete-remote`: delete remote data, branches, or resources
- `prod-write`: write to a production database or system

Write `Gate: none` when the work takes no reserved action, else list them (e.g.
`Gate: deploy, prod-write`). Read-only production queries and read-only Executor inspection tools
are not `prod-write`; mutating Executor ops (e.g. `tools.heroku.config.set`, `releases.rollback`,
`dynos.restart`/`scale`) count as reserved `Gate:` actions.

## Design views

Include only the views tasks actually need (~15 lines each, naming the file each view extends,
using `diff` blocks when extending existing code):

- **Binding system views (cross-task boundaries):** Sequence (Mermaid `sequenceDiagram`),
  Contract (endpoint/event request, response, errors), Data model (SQL or schema diff), Shared
  types, States (Mermaid `stateDiagram` or union type).
- **Optional program views (within-task suggestions):** Signatures (no bodies), shallow file
  Layout, Call or Component tree, or 5–10 lines of Pseudocode for branching logic.

## PRD template (v2)

```
Source             The ticket and any links or context the user gave.
Goal*              One line: what changes for the user.
Kind               bug, feature, refactor or chore; then short or full (a brief has no PRD).
Gate*              `none`, or reserved external actions execution must pause before running.
Glossary of terms  Required: plain-language definitions of domain, internal, or technical terms
                   used in the PRD (write `none` only if no specialized terms appear).
Acceptance         Items an observer can check and could find false. At least one, or `unknown`.
Scope              What may change, and what must not.
Verify plan        How verify will prove each item in the running app; for a refactor, the baseline.
Decisions          Each with its default, what would change it, and whether it can be undone. Mark
                   any that becomes an ADR, and the slice that writes it.
Design             Views of the target. `skipped` when Kind is short.
Research notes     Facts with file:line or link citations; for a bug, the repro and the root cause.
Unknowns           What is still missing, so a later phase can fill it.
Tasks*             One row per build task: id | slice | what | repo | files | after | base | verify.
Log                Dated notes from any phase.
(* a build can't start without it)
```

A short plan has only Source, Goal, Kind, Gate, Glossary of terms, Acceptance, Tasks and Log.

## Keeping the PRD current

The PRD is a living document during execution. Builders may update it in place when requirements
change or new facts surface, and escalations return here when a larger reshape is needed. Edit
the PRD in place and add a dated Log line saying what changed and why: a settled decision, a
filled Unknown, a revised acceptance item, or a new/updated Tasks row.
<!-- if:devin -->

"In place" means a new revision of the same PRD: read the head with
`tools.prd.getRevision({ prdId })`, edit the Markdown, and save it with
`tools.prd.revise({ expected: { prdId, revisionId }, markdown, actor })`. A stale-write error
means someone saved first: read the head again and reapply your edit. Add the Log line with
`tools.prd.appendLog`; it does not create a revision.
<!-- endif -->

## Finishing

<!-- if:local -->
Publish the PRD and continue (if the user sends feedback mid-flight, update the PRD in place):
- Report the PRD path (`~/.sdlc/prd/<slug>/prd.md`), Goal, Tasks table, defaults taken, and
  proceed directly to `/sdlc-build <slug> <task id>` (single task) or `/sdlc-swarm <slug>`
  (multi-task), or `/sdlc-build <brief>` for brief-sized work.
<!-- endif -->
<!-- if:devin -->
Publish the PRD in the `prd` app with its page linked on the ticket (leaving the ticket description
untouched) and move straight forward without blocking on human approval (if the user replies with
adjustments mid-flight, save a new revision with `tools.prd.revise`):
- Post a brief status update (Linear ticket URL, PRD page URL and `prdId`, Goal, Tasks table, defaults
  taken) and proceed directly into `/sdlc-swarm` to dispatch build sessions (or `/sdlc-build` for
  a brief).
<!-- endif -->
