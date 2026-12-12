---
name: phase-plan
description: Phase 1 of 5. Turn a request into a PRD with a task plan, saved at ~/.agent-board/prd/<slug>/prd.md. Type /phase-plan <request>.
disable-model-invocation: true
---

# Plan

You are at the plan phase. Turn the user's request into a PRD (product requirements doc) with a
task plan, sized to the work. Write as much of it as you can, write down what is still open,
then hand it over. The PRD is the work's record: every later phase reads it and adds to it.
Stop for the user only on a blocker (see Blockers).

Phases, in order: plan (you are here), build, verify, review, learn.

## Inputs

- The request: the user's message, word for word. It may link a ticket.
- The slug: a short kebab-case name for this work. Use the one the user gives, or choose one.
- The PRD's path: `~/.agent-board/prd/<slug>/prd.md`. When that file exists, this is a change to work
  under way: see Keeping the PRD current.

## Writing the PRD

Take the steps in order. Meet each step's "done when" before you start the next.

1. Restate. In one or two sentences, say what the user wants and the problem behind it, from
   their user's side: who can do what they could not do before. This is the Goal. Then name the
   kind of work (bug, feature, refactor or chore) and its size:
   - brief: one task with nothing to decide. No PRD. Reply with the brief (what the user wants
     and what done looks like) and the line `/phase-build <the brief>`, then stop. Skip the
     other steps.
   - short: one slice in one repo with no new contract, type or table.
   - full: anything else.
   Done when the Goal would stay true under a different implementation.

2. Research. Read the linked ticket and its comments. Trace every system the request touches:
   screen, endpoint, job, table, flag, analytics event. Read primary sources (the code, the
   schema, the vendor's own docs, the running system) and cite each fact with file:line or a
   link. For a bug, reproduce it first and find the first place the code goes wrong; put the
   repro command and that file:line in Research notes. Read every field your claim depends on
   in full, never a cut-off preview. When the code does not explain what you see, re-read the
   data before you write an Unknown. Read-only production queries (SELECT, WITH, EXPLAIN) need
   no approval: run them now.
   Done when each system the change touches is listed, every fact has a citation, and a bug has
   a repro you ran and a root cause.

3. Name things. Use the words the code and the repo's GLOSSARY.md use, one term per thing in
   every section. Where the user's words and the code disagree, record a decision.
   Done when each term in Goal has one meaning.

4. Write the acceptance items. Each is one thing an observer can check and could find false:
   where to look (a screen, a command, an endpoint) and the state that proves it. Test each
   rule in the request against a concrete edge case, such as an empty list, a second click or
   a signed-out user. Each edge case becomes an acceptance item, a scope exclusion or a
   decision. Build writes a failing check from each item and verify proves each one.
   Done when every item names where to look and the state that proves it.

5. Shape and draw. Full plans only. Name the data the tasks share before you plan any task:
   the types, the table columns, the API contract. Sketch two shapes for the change and choose
   the one where each piece of state has one owner. Record the shape you chose, the one you
   rejected and one line of why under Decisions. Write the Design section as views of the
   chosen shape (Design views, below): a code block with one line of text above it, a `diff`
   block where the shape already exists, every name from the code or step 3, and the file each
   view extends. Design is binding where tasks meet: contracts, shared types and the data
   model. Inside one task it is a suggestion the builder may change. A decision that is hard to
   reverse, would surprise a later reader and was a real trade-off becomes an ADR file in the
   repo, written by the first slice that builds it.
   Done when every contract, shared type and table the tasks share is drawn, and every view is
   used by a task.

6. Grill the draft. List every point you would otherwise have to guess, and research each one.
   What research can't settle is an open question. Write it down and keep going: a decision
   with your recommended default under Decisions, which the build goes ahead on, or a line
   under Unknowns for a later phase to fill. Put a decision after any decision it depends on.
   Done when every point in the PRD is a cited fact, a decision with a default, or an Unknown.

7. Plan the tasks as vertical slices. A slice is a thin path through every layer the change
   touches (schema, endpoint, logic, screen, tests) that someone can verify on its own once it
   lands. Cut by behavior, never by layer: recut a task named "the schema" or "all the
   endpoints". The first slice is the thinnest path that reaches every layer, so later slices
   build on a path proven to connect. A shared type, contract or migration lands in the first
   slice that needs it. Prefer many thin slices to a few thick ones.
   A slice is one PR. Where it crosses repos it gets one row per repo, and the contract in
   Design lets those rows run at the same time. Order slices with "after"; rows that run at the
   same time touch separate files. Each row names the acceptance items its slice covers, the
   branch it is cut from and the command that verifies it.
   Done when every acceptance item belongs to a slice, each slice can be verified on its own,
   and no two rows that run at the same time name the same file.

8. Save. Write the PRD from the template below to `~/.agent-board/prd/<slug>/prd.md`, with `unknown`
   where a section can't be filled yet.
   Done when you have read the saved file back.

## Blockers

A blocker is the only thing that stops the plan for the user. Everything else is an open
question: write it in the PRD and finish.

The list of blockers is not written yet. It will name the information a build can't start
without and the plan can't find by research. Until it is written, the one blocker is a
reserved action:
- deploy: release to production
- secrets: create, read or change a secret or credential
- spending: anything that costs money
- delete-remote: delete remote data, branches or resources
- prod-write: write to a production database or system

The PRD's `Gate:` line records them. Write `Gate: none` when the work takes no reserved
action, else the ones it takes, such as `Gate: deploy, prod-write`. A comment may follow:
`Gate: none (docs only)`. Read-only production queries are not prod-write.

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
Gate*          `none`, or the reserved actions the build takes.
Acceptance     Items an observer can check and could find false. At least one, or `unknown`.
Scope          What may change, and what must not.
Verify plan    How a later phase will prove it works.
Decisions      Each with its default. Mark any that becomes an ADR, and the slice that writes it.
Design         Views of the target. `skipped` when Kind is short.
Research notes Facts with file:line or link citations; for a bug, the repro and the root cause.
Unknowns       What is still missing, so a later phase can fill it.
Tasks*         One row per build task: id | slice | what | repo | files | after | base | verify.
Log            Dated notes from any phase.
(* a build can't start without it)

A short plan has only Source, Goal, Kind, Gate, Acceptance, Tasks and Log.

## Keeping the PRD current

The PRD changes while the build runs. A builder's question, a task that keeps failing or a
change from the user comes back to plan. Edit the PRD in place then, and add a dated Log line
that says what changed and why: a settled decision, a filled Unknown, a new or removed Tasks
row. A change that adds a reserved action changes the Gate line.

When a builder's question arrives with the builder's default, take the default unless the PRD
or the code say otherwise, and record it under Decisions.

## Finishing

End with one of:
- The saved PRD: its path, the Goal, the acceptance items, the Tasks table, each decision with
  its default, the Gate line, and the line that starts the first task:
  `/phase-build <slug> <task id>`. The user starts each build; starting one approves the
  reserved actions the Gate names.
- The brief, for brief-sized work.
- A blocker, as one question with what you would do.
