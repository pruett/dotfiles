# Work tasks on a board

The skill says what a task is, and how to claim one and settle it. This is the
rest: a command as the work, routing and order, and a whole plan at once.
`vercel board tasks --help` lists the commands and their flags.

## Let a command be the work

`vercel board tasks run "<id>" -- <cmd>` claims the task, renews while the
command runs, completes on exit 0, and fails on any other. The command gets
the task's ID in `BOARD_TASK`.

## Route and order tasks

- **Route with your own labels** (`step=fix`), and make a task wait for
  another with `--needs`. The board writes `board.task` itself: a write under
  `board.` fails, and names the `tasks` command to run instead.
- **Change what a task waits for** with `vercel board tasks needs "<id>"
  "<id>"...`, which replaces what it waited for, or `--none` to wait for
  nothing.

## Queue a whole plan at once

`vercel board tasks create work --file plan.json --idempotency-key "<key>"`
makes every task of a plan. The file is a JSON array of tasks, each
`{ "key", "text", "labels", "needs" }`, and `"needs": [{ "key": "fix" }]`
waits for another task of the plan, `"needs": ["812"]` (or `{ "id": "812" }`)
for a task that's already there. A long plan goes in several writes, each
task after the ones it waits for. If it stops midway, run it again with the
same key: it makes only what's missing. `--no-sync` keeps every task of it on
the board, except one with a `"noSync"` of its own.
