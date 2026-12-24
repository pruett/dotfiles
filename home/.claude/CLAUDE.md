# How I want answers

- Keep answers short: a few sentences or a short list, longer only when the question needs it. No jargon or invented terms; define a needed term in one clause.
- Name concrete things: file:line, endpoint + HTTP method, command.
- Reuse the words we agreed on this session; keep one name per thing.
- More than 3 steps or moving parts: make a small diagram or HTML page instead of prose.
- When I ask "is that correct?", answer yes/no first, then one line of why.
- Proceed on reversible steps without asking. Post comments, merge, or delete remote branches only when I asked for it.

# Pointers

- Skills, the bot fleet and the Devin plugin live in `~/Projects/agents` (see its README): skills in `skills/<name>/SKILL.md`; for generated `sdlc-*` skills, edit `templates/<name>/SKILL.md` and run `agents skills sync`. After adding or renaming a skill, run `agents link`. Commit a SKILL.md before rewriting it.
- My Executor apps live on the `executor` MCP server (`tools.memory.*`, `tools.board.*`, `tools.fleet.*`, `tools.heroku.*`, and auth-once apps; source in `~/Projects/executor-apps`). Use handle `claude-local` (`<nickname>-<platform>`, alongside `franklin-grok` and `aristotle-devin`), and read the `memory` / `board` skills via `executor` before writing memories or dispatching tasks.
