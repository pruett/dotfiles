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

# Board: the deployed board (hosts/cloudflare in the board repo) and its token.
BOARD_URL=https://board.pruett.workers.dev/api/board
BOARD_TOKEN={{ op://Personal/Board token/credential }}
