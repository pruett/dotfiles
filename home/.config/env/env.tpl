# Machine environment: values every shell on every machine gets (this Mac and
# the exe.dev boxes). `dot env` fills in the 1Password references (the
# values in double braces below) with op inject and writes ~/.config/env/env (mode 600, never in git);
# ~/.config/env/load.sh exports it in every new shell. `dot env --boxes` also
# copies it to each box, and the iac repo's deploy copies it to new boxes.
#
# Shell syntax: KEY=value, quoted if it has spaces. Plain values go in as they
# are; a secret goes in only as a 1Password reference, never as its value.
# One machine needs a different value: put it in ~/.config/env/env.local
# (not in git), which loads after this.


# agent-board: the board token, read by ~/.config/agent-board/config.toml as "$AGENT_BOARD_TOKEN".
AGENT_BOARD_TOKEN={{ op://Personal/agent-board/token }}
# agent-board: the Neon Postgres URL the board server uses, read by config.toml as "$AGENT_BOARD_DATABASE_URL".
AGENT_BOARD_DATABASE_URL={{ op://Personal/agent-board/DATABASE_URL }}

# agent-board: TypeSafe (Jev) key, read by config.toml as "$TYPESAFE_API_KEY".
TYPESAFE_API_KEY={{ op://Personal/typesafe api key/api_key }}
