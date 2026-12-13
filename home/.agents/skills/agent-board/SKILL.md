---
name: agent-board
description: "Control and work on Agent Board (the 5-phase SDLC protocol over Vercel Board) via the `agent-board` CLI or MCP gateway. Use when checking what tasks are open or need attention, answering questions, filing requests, writing or approving PRDs, claiming and executing plan/build/verify/review/learn tasks, or inspecting project reports."
metadata:
  agent-board-stub: "1"
---
<!-- Installed by "agent-board skill setup". Remove it with "agent-board skill remove". -->

Run `agent-board skill show` (or `agent-board --skill`) and follow the guide it prints. The guide comes from
the installed `agent-board` CLI, so it describes the commands available in that version.

If `agent-board` is not on `PATH` and you are connected via MCP (`/mcp`), use the `agent-board` MCP tools
directly (`inbox`, `claim`, `thread`, `prd_show`, `rules_show`, `done`, `fail`, `ask`, `request`, `plan_*`, `project_*`).
