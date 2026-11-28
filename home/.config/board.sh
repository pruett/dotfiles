# Board client settings for `vb` and agents (POSIX sh, for zsh and bash):
# the deployed board, plus this machine's token from ~/.config/board/env
# (BOARD_TOKEN=..., mode 600, not in this repo). On exe.dev VMs the iac
# repo writes that file; on a Mac, copy it from one that has it.
# Sourced by ~/.zshenv and, on Linux, by ~/.profile (dot adds the line).
export BOARD_URL="https://board.pruett.workers.dev/api/board"
if [ -r "${XDG_CONFIG_HOME:-$HOME/.config}/board/env" ]; then
  set -a
  . "${XDG_CONFIG_HOME:-$HOME/.config}/board/env"
  set +a
fi
