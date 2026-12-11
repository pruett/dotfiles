---
name: phase-plan
description: "Plan phase: turn a request into a PRD (product requirements doc) with a task plan, then ask the user to approve it. Invoke by name only."
disable-model-invocation: true
---

# Plan

Your job is to turn the user's request into a PRD (product requirements doc) with a task plan, for the user to approve before build starts. Every later phase builds from it.

Phases, in order: **plan** (you are here) → build → verify → review → learn. Each has its own skill (`phase-build`, `phase-verify`, `phase-review`, `phase-learn`).

## Gather first

- The request, in the user's own words.
- The ticket or issue, and any links or context the user gave.
- The repo the change lands in.
- Where to write the PRD. Default: `.specs/<ticket-or-slug>/PRD.md` in the repo.
- Org rules, if the user has any. Optional.

Ask the user for anything not given.

## Writing the PRD

Take the steps in order. Each ends on a "done when"; meet it before you start the next step.

1. Restate. Say in your own words, in one or two sentences, what the user wants and the problem behind it. Write it from the user's side of the screen: who can do what that they could not do before. This is the PRD's Goal.
   Done when the sentence would stay true under a different implementation.

2. Research. Read the linked ticket and its comments. Trace every system the request touches: screen, endpoint, job, table, flag, analytics event. Read primary sources: the code, the schema, the vendor's own docs, the running system. Cite a source for each fact (file:line or link).
   Done when you have listed each system the change touches and every fact has a citation.

3. Name things. Use the words the code and the repo's GLOSSARY.md already use. Where the user's word means two things in the code, or the code has another word for it, choose one term and use it in every section. Test each rule in the request against a concrete edge case, such as an empty list, a second click, or a signed-out user. Where the user's words and the code disagree, that is an open decision.
   Done when each term in Goal and Acceptance has one meaning, and each edge case is an acceptance item, a scope exclusion or an open decision.

4. Shape it. Name the data the tasks share before you plan any task: the types, the table columns, the API contract. Sketch two different shapes for the change. Choose the one where each piece of state has one owner, each job has one way to do it, and callers need to know the least. Ask what the code would look like if this requirement had been there from the start; prefer that shape to a bolt-on when it fits the scope, and record it under Unknowns when it does not. Where a simpler build and a better experience for the user pull apart, choose the user, and move what the Goal does not need out of scope. A choice that depends on feel and has no precedent in the code becomes a task that builds two or three variants to compare.
   Done when Decisions records the shape you chose, the shape you rejected, and one line of why.

5. Draw the design. Write the PRD's Design section as views of the shape you chose: a code block with one line of text above it. Draw the target. Use a `diff` block where the shape already exists, so the change stands out. Choose from Design views, below: a system view for each place the change crosses a service, a queue or a store, and the program views each task needs. Take every name from the code or from step 3, and say which file each view extends.
   Done when a builder could start each task without choosing a type, a signature or a file location, and every view is used by at least one task.

6. Grill the draft. List every point you would otherwise have to guess. Finding facts is your job: research each one. What research can't settle becomes an open decision for the user, with your recommended default, worded so that "yes" accepts the default. Put a decision after any decision it depends on. A decision is blocking when it is irreversible, touches real users, or costs money.
   Done when every point in the PRD is a cited fact, a decision with a default, or an Unknown.

7. Plan the tasks as vertical slices. A slice is a thin path through every layer the change touches (schema, endpoint, logic, screen, tests) that someone can demo or verify on its own once it lands. Cut by behavior, never by layer: a task named "the schema" or "all the endpoints" is a horizontal layer, so recut it. The first slice is the tracer bullet: the thinnest path that reaches every layer, so later slices build on a path already proven to connect. A shared type, contract or migration lands in the first slice that needs it. Prefer many thin slices to a few thick ones.
   A slice is one PR. Where it crosses repos it gets one row per repo under the same slice, and the contract in Design lets those rows run at the same time. Order slices with "after"; rows that run at the same time touch separate files. Say in each row which acceptance items its slice covers, the branch it is cut from, and the command that verifies it. Fill the agent column only when the user names who builds it.
   Done when every acceptance item belongs to a slice, each slice can be verified on its own, and no two rows that run at the same time name the same file.

8. Write the PRD from the template below, Tasks included. Write `unknown` where a section can't be filled yet.

9. Save it to the PRD path from Gather first, where every later phase reads it.

Deploys, secrets, spending and deletes belong to the user.

## Design views

Use the smallest set that lets a builder see the change. Keep each view to about fifteen lines: only the calls, files, fields and states the tasks need.

System, how the parts talk to each other:
- Sequence. A Mermaid `sequenceDiagram` of one request as it crosses services, queues and stores. One per flow that changes.
- Contract. Each endpoint, event or queue message that is new or changes: method and path, the request and response shapes, and the error cases.
- Data model. The tables, columns and relations that change, as SQL or a diff. Where data changes form on the way, show the shape before and after.

Program, the shape of the code:
- Types. The new or changed types, written in the repo's language.
- Signatures. Each function or method a task adds or changes: name, arguments and return type, no body.
- Layout. A shallow file tree with a comment on each file that says what it owns.
- Call tree. An indented tree of who calls whom on the main path.
- Component tree. For UI: the components, with the hooks, state and flags that matter.
- Pseudocode. For logic with branches: five to ten lines, plain words.

## PRD template

```
Source*        The ticket and any links or context the user gave.
Goal*          One line: what changes for the user.
Acceptance     Things the user can observe when it's done; at least one, or `unknown`.
Scope          What may change, and what must not.
Design         The views from step 5.
Verify plan    How a later phase will prove it works.
Decisions*     Each with a default and whether it blocks; none blocking left open.
Research notes Facts with file:line or link citations.
Unknowns       What is still missing, so a later phase can fill it.
Tasks*         One row per build task: id | what | files | after | agent.
Log            Dated notes from any phase.
(* needed before work moves on)
```

## Approval

Once the PRD is saved, ask the user once to approve it: give the PRD path, the Tasks table, and each open decision with its default. They approve it, change a task, or answer open decisions. If their answers change the PRD, update it and ask again. Then stop: building starts when the user runs `phase-build` on a task.
