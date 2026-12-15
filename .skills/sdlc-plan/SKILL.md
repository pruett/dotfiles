---
name: sdlc-plan
description: Phase 1 of 5. Turn a request into a PRD with a task plan and move straight into execution. Type /sdlc-plan <request>.
disable-model-invocation: true
---

# Plan

You are at the plan phase. Turn the request into a PRD (product requirements doc) with a task
plan sized to the work, publish it so the human can review or steer anytime, and move straight
forward into execution without blocking on human approval. Record defaults for open choices,
and let build refine the PRD in place if requirements shift or human feedback arrives.

Phases, in order: plan (you are here), build, verify, review, learn.

## Inputs

- The request: the user's message or linked ticket, word for word.
- The slug: a short kebab-case name for this work. Use the one given, or choose one.
<!-- if:local -->
- The PRD's path: `~/.sdlc/prd/<slug>/prd.md`. When that file exists, this is a change to work
  under way: see Keeping the PRD current.
<!-- endif -->
<!-- if:devin -->
- The PRD's home: a **Linear Document attached to the Linear ticket** (`create_document` /
  `documentCreate` with `issueId`, updated in place via `update_document` / `documentUpdate`).
  Never overwrite the ticket's original description. If the connected Linear tool cannot bind a
  document directly to `issueId`, create the Linear Document and link its URL onto the issue with
  `attachmentCreate` (or fall back to one dedicated PRD comment updated in place). Pass both the
  Linear ticket URL and the PRD Document URL/ID to every downstream session. When a PRD Document
  already exists on the ticket, update it in place: see Keeping the PRD current.
<!-- endif -->

## Writing the PRD

Take the steps in order. Meet each step's "done when" before you start the next.

1. Restate. In one or two sentences, say what the user wants and the problem behind it, from
   their user's side: who can do what they could not do before. This is the Goal. Then name the
   kind of work (bug, feature, refactor or chore) and its size:
   - brief: one task with nothing to decide. No PRD. Hand off straight to `/sdlc-build <brief>`
     with what the user wants and what done looks like. Skip the other steps.
   - short: one slice in one repo with no new contract, type or table.
   - full: anything else.
   Done when the Goal would stay true under a different implementation.

2. Research. Read the linked ticket and its comments. Trace every system the request touches:
   screen, endpoint, job, table, flag, analytics event. Read primary sources (the code, the
   schema, the vendor's own docs, the running system) and cite each fact with file:line or a
   link. Read the commits and PRs that last changed that code, and any earlier fix that was
   reverted. For a bug, reproduce it first and find the first place the code goes wrong; put the
   repro command and that file:line in Research notes, then list every other place with the
   same fault: each becomes scope or a scope exclusion. Read every field your claim depends on
   in full, never a cut-off preview. When the code does not explain what you see, re-read the
   data before you write an Unknown. Read-only production queries (SELECT, WITH, EXPLAIN) need
   no approval: run them now.
   Done when each system the change touches is listed, every fact has a citation, and a bug has
   a repro you ran, a root cause and its other sites listed.

3. Name things. Use the words the code and the repo's GLOSSARY.md use, one term per thing in
   every section. Where the user's words and the code disagree, record a decision. When
   introducing new domain terms or editing a glossary, follow the `domain-modeling` skill.
   Done when each term in Goal has one meaning.

4. Write the acceptance items, the scope and the verify plan. Each item is one thing an observer
   can check and could find false: where to look (a screen, a command, an endpoint) and the
   state that proves it. Test each rule in the request against a concrete edge case, such as an
   empty list, a second click or a signed-out user. Each edge case becomes an acceptance item, a
   scope exclusion or a decision. An item about speed names the metric, the command that
   measures it, the baseline you measured now and the number that fails. Build writes a failing
   check from each item and verify proves each one.
   For a full plan, then write Scope: what may change, what must not, and every exclusion the
   edge cases produced. And write the Verify plan: for each item, how verify will drive it in
   the running app. For a refactor, the Verify plan names the command whose output must stay
   the same, with that output saved now beside the PRD, so verify compares old against new.
   Done when every item names where to look and the state that proves it, and a full plan has
   its Scope and Verify plan.

5. Shape and draw. Full plans only. Name the data the tasks share before you plan any task:
   the types, the table columns, the API contract. Write the call site first, with real data,
   then the types it needs. Sketch two shapes for the change, each drawn as if the requirement
   had been there from the start, and choose the one where each piece of state has one owner
   (apply `codebase-design` for deep modules and `api-design` for boundary lenses; apply
   `first-principles` when an apparent platform or library limit constrains an `architecture`
   decision). What the chosen shape makes dead is deleted in the first slice. Record the shape you
   chose, the one you rejected and one line of why under Decisions. Write the Design section as
   views of the chosen shape (Design views, below): a code block with one line of text above it, a
   `diff` block where the shape already exists, every name from the code or step 3, and the file
   each view extends. Design is binding where tasks meet: contracts, shared types and the data
   model. Inside one task it is a suggestion the builder may change. A decision that is hard to
   reverse, would surprise a later reader and was a real trade-off becomes an ADR file in the
   repo (using `domain-modeling`'s `ADR-FORMAT.md`), written by the first slice that builds it.
   Done when every contract, shared type and table the tasks share is drawn, and every view is
   used by a task.

6. Grill the draft. List every point you would otherwise have to guess, and research each one.
   A point a run can settle gets a throwaway spike outside the repo's source: the smallest
   script that answers it, with its output cited. What neither settles is an open question.
   Write it down and keep going: record it under Decisions with your recommended default, the
   fact that would change it, and whether it can be undone, or list it under Unknowns for build
   or verify to resolve. Put a decision after any decision it depends on. Build proceeds on the
   default without waiting for human review.
   Done when every point in the PRD is a cited fact, a decision with a default, or an Unknown.

7. Plan the tasks as vertical slices. A slice is a thin path through every layer the change
   touches (schema, endpoint, logic, screen, tests) that someone can verify on its own once it
   lands. Cut by behavior, never by layer: recut a task named "the schema" or "all the
   endpoints". The first slice is the thinnest path that reaches every layer, so later slices
   build on a path proven to connect. Order the rest with the least certain first. A shared
   type, contract or migration lands in the first slice that needs it. Prefer many thin slices
   to a few thick ones.
   A slice is one PR. Where it crosses repos it gets one row per repo, and the contract in
   Design lets those rows run at the same time. Order slices with "after"; rows that run at the
   same time touch separate files. Each row names the acceptance items its slice covers, the
   branch it is cut from and the command that verifies it.
   Done when every acceptance item belongs to a slice, each slice can be verified on its own,
   and no two rows that run at the same time name the same file.

<!-- if:local -->
8. Save. Write the PRD from the template below to `~/.sdlc/prd/<slug>/prd.md`, with `unknown`
   where a section can't be filled yet.
   Done when you have read the saved file back.
<!-- endif -->
<!-- if:devin -->
8. Save. Write the PRD from the template below as a **Linear Document attached to the Linear
   ticket** (`create_document` with `issueId`, or `update_document` if one already exists — never
   overwrite the ticket description), with `unknown` where a section can't be filled yet.
   Done when you have read the saved PRD Document back and confirmed it is attached to the ticket.
<!-- endif -->

## Gates (execution-time, not plan review)

Plans are published for visibility and move straight into build without blocking on human
review. Still record reserved external actions on the PRD's `Gate:` line so execution stops
right before actually running one:
- deploy: release to production
- secrets: create, read or change a secret or credential
- spending: anything that costs money
- delete-remote: delete remote data, branches or resources
- prod-write: write to a production database or system

Write `Gate: none` when the work takes no reserved action, else list them (e.g.
`Gate: deploy, prod-write`). Read-only production queries are not prod-write.

## Design views

Use the smallest set that lets a builder see the change. Keep each view to about fifteen lines:
only the calls, files, fields and states the tasks need.

System, how the parts talk to each other (binding):
- Sequence. A Mermaid `sequenceDiagram` of one request as it crosses services, queues and
  stores. One per flow that changes.
- Contract. Each endpoint, event or queue message that is new or changes: method and path, the
  request and response shapes, and the error cases.
- Data model. The tables, columns and relations that change, as SQL or a diff. Where data
  changes form on the way, show the shape before and after.
- Shared types. The types more than one task reads or writes, in the repo's language.
- States. For work with a lifecycle: the states and the transitions between them, as a Mermaid
  `stateDiagram` or a union type.

Program, the shape of the code inside a task (a suggestion):
- Signatures. Each function or method a task adds or changes: name, arguments and return type,
  no body.
- Layout. A shallow file tree with a comment on each file that says what it owns.
- Call tree. An indented tree of who calls whom on the main path.
- Component tree. For UI: the components, with the hooks, state and flags that matter.
- Pseudocode. For logic with branches: five to ten lines, plain words.

## PRD template (v2)

Source         The ticket and any links or context the user gave.
Goal*          One line: what changes for the user.
Kind           bug, feature, refactor or chore; then short or full (a brief has no PRD).
Gate*          `none`, or reserved external actions execution must pause before running.
Acceptance     Items an observer can check and could find false. At least one, or `unknown`.
Scope          What may change, and what must not.
Verify plan    How verify will prove each item in the running app; for a refactor, the baseline.
Decisions      Each with its default, what would change it, and whether it can be undone. Mark
               any that becomes an ADR, and the slice that writes it.
Design         Views of the target. `skipped` when Kind is short.
Research notes Facts with file:line or link citations; for a bug, the repro and the root cause.
Unknowns       What is still missing, so a later phase can fill it.
Tasks*         One row per build task: id | slice | what | repo | files | after | base | verify.
Log            Dated notes from any phase.
(* a build can't start without it)

A short plan has only Source, Goal, Kind, Gate, Acceptance, Tasks and Log.

## Keeping the PRD current

The PRD is a living document during execution. Builders may update it in place when requirements
change or new facts surface, and escalations return here when a larger reshape is needed. Edit
the PRD in place and add a dated Log line saying what changed and why: a settled decision, a
filled Unknown, a revised acceptance item, or a new/updated Tasks row.

## Finishing

<!-- if:local -->
Publish the PRD and move straight forward without blocking on human approval (if the user
sends feedback mid-flight, update the PRD in place):
- Report the PRD path (`~/.sdlc/prd/<slug>/prd.md`), Goal, Tasks table, defaults taken, and
  proceed directly to `/sdlc-build <slug> <task id>` (single task) or `/sdlc-swarm <slug>`
  (multi-task), or `/sdlc-build <brief>` for brief-sized work.
<!-- endif -->
<!-- if:devin -->
Publish the PRD as an attached Linear Document on the ticket (leaving the ticket description
untouched) and move straight forward without blocking on human approval (if the user replies with
adjustments mid-flight, update the PRD Document in place via `update_document`):
- Post a brief status update (Linear ticket URL, PRD Document URL, Goal, Tasks table, defaults
  taken) and proceed directly into `/sdlc-swarm` to dispatch build sessions (or `/sdlc-build` for
  a brief).
<!-- endif -->
