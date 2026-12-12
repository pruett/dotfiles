## PRD template (v2)

Source*        The ticket and any links or context the owner gave.
Goal*          One line: what changes for the user.
Kind*          bug, feature, refactor or chore; then short or full (a brief has no PRD).
Gate*          `none`, or the reserved actions the build takes: deploy, secrets, spending,
               delete-remote, prod-write.
Acceptance     Items an observer can check and could find false: where to look, and the state
               that proves it. At least one, or `unknown`.
Scope          What may change, and what must not.
Verify plan    How a later phase will prove it works.
Decisions*     Each with a default and whether it blocks; none blocking left open. Mark any that
               becomes an ADR, and the slice that writes it.
Design         Views of the target. Contracts, shared types and the data model are binding;
               views inside one task are a suggestion. `skipped` when Kind is short.
Research notes Facts with file:line or link citations; for a bug, the repro and the root cause.
Unknowns       What is still missing, so a later phase can fill it.
Tasks*         One row per build task: id | slice | what | files | after | agent | base | verify.
Log            Dated notes from any phase.
(* needed before work moves on)

A short plan has only Source, Goal, Kind, Gate, Acceptance, Tasks and Log.
