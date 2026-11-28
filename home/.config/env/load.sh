# Export the machine environment (see env.tpl) into this shell: ~/.config/env/env,
# then ~/.config/env/env.local for this machine's overrides. POSIX sh, for zsh
# and bash. Sourced by ~/.zshenv (Mac) and the top of ~/.bashrc (exe.dev boxes).
for _dot_env in "${XDG_CONFIG_HOME:-$HOME/.config}/env/env" "${XDG_CONFIG_HOME:-$HOME/.config}/env/env.local"; do
  if [ -r "$_dot_env" ]; then
    set -a
    . "$_dot_env"
    set +a
  fi
done
unset _dot_env
