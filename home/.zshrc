# ========================================
# ZSH Configuration
# ========================================
# Modular ZSH configuration managed by GNU Stow
#
# Load order:
#   1. PATH management (Homebrew + custom binary paths)
#   2. Dependency check (validates required tools)
#   3. Homebrew zsh functions (fpath)
#   4. FZF integration (fuzzy finder)
#   5. zsh-vi-mode plugin (defers FZF & fzf-tab keybindings via zvm_after_init)
#   6. Aliases
#   7. Custom functions (via fpath autoload)
#   8. Syntax highlighting
#   9. Autosuggestions
#   10. Tab completions (zstyles only - fzf-tab loaded in zvm_after_init)
#   11. Zoxide (smart cd)
#   12. GPG (tty for commit-signing passphrase prompts)
#   13. Local config (optional, gitignored)
#   14. Starship prompt
#
# ========================================
# shellcheck shell=bash disable=SC1091  # zsh; sourced files are not followed

# --------
# PATH Management (must come before depcheck)
# --------
source "$XDG_CONFIG_HOME/zsh/extras/path.zsh"

# --------
# Dependency Check
# --------
source "$XDG_CONFIG_HOME/zsh/extras/depcheck.zsh"

# --------
# Homebrew
# --------
# brew shellenv runs in path.zsh. It only adds site-functions, not the core functions dir containing
# is-at-least, add-zsh-hook, compinit, bashcompinit, etc. Add it explicitly so
# plugins loaded below can find these. typeset -U prevents duplicates on reload.
fpath=("$HOMEBREW_PREFIX/share/zsh/functions" "${fpath[@]}")
typeset -U fpath

# --------
# FZF Integration
# --------
source "$XDG_CONFIG_HOME/zsh/extras/fzf.zsh"

# --------
# zsh-vi-mode (load before Starship to avoid conflicts)
# --------
# Define what to run after zsh-vi-mode initializes to prevent keybinding conflicts
function zvm_after_init() {
  # Re-initialize FZF keybindings after vi-mode is done
  eval "$(fzf --zsh)"

  # Enable fzf-tab after vi-mode to prevent Tab key conflicts
  if [[ -f $XDG_CONFIG_HOME/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
    source "$XDG_CONFIG_HOME/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh"
  fi
}

# Initialize immediately at source time instead of at first precmd, so
# Starship (loaded last) wraps zvm's ZLE widgets exactly once. The default
# deferred init runs after Starship and the mutual wrapping of
# zle-keymap-select recurses until FUNCNEST is exceeded.
# shellcheck disable=SC2034  # read by the plugin
ZVM_INIT_MODE=sourcing

source "$(brew --prefix zsh-vi-mode)/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh"

# ---------
# Aliases
# ---------
source "$XDG_CONFIG_HOME/zsh/extras/aliases.zsh"

# ---------
# Functions (using fpath autoload)
# ---------
fpath=("$XDG_CONFIG_HOME/zsh/functions" "${fpath[@]}")
autoload -Uz wt help fzf-file fzf-cd fzf-git-branch fzf-env

# --------
# Syntax Highlighting
# --------
source "$(brew --prefix zsh-syntax-highlighting)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# --------
# Autosuggestions
# --------
source "$(brew --prefix zsh-autosuggestions)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
bindkey '^f' autosuggest-accept

# --------
# Tab Completions
# --------
source "$XDG_CONFIG_HOME/zsh/extras/tabcomp.zsh"

# --------
# Mise (runtime version manager: ruby, etc.)
# --------
eval "$(mise activate zsh)"

# --------
# Zoxide
# --------
# Prevent zoxide from being loaded when CLAUDECODE is set to 1
if [[ "$CLAUDECODE" != "1" ]]; then
    eval "$(zoxide init --cmd cd zsh)"
fi

# --------
# gcloud
# --------
# PATH entry for the SDK lives in path.zsh.
# The next line enables shell command completion for gcloud.
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/google-cloud-sdk/completion.zsh.inc"; fi

# --------
# GPG
# --------
# Tells gpg which terminal to use when it needs to prompt for a passphrase
# (git commit signing). Without this, signing fails with "Inappropriate ioctl".
GPG_TTY=$(tty); export GPG_TTY

# --------
# Local Config (optionally load gitignored config)
# --------
if [[ -f $XDG_CONFIG_HOME/zsh/extras/.zshrc.local.zsh ]]; then
    source "$XDG_CONFIG_HOME/zsh/extras/.zshrc.local.zsh"
fi

# --------
# Starship Prompt
# --------
eval "$(starship init zsh)"
# Safe-chain Zsh initialization script (absent on exe.dev VMs)
[[ -r "$HOME/.safe-chain/scripts/init-posix.sh" ]] && source "$HOME/.safe-chain/scripts/init-posix.sh"

# BEGIN FH SAFECHAIN PATH
# Prepend SafeChain setup-ci shims so bun/npm/yarn/pnpm resolve through
# wrappers even when ~/.bun/bin (or Homebrew) appears earlier in PATH.
# Absolute-path invokes (e.g. ~/.bun/bin/bun) still bypass — avoid those.
export PATH="${HOME}/.safe-chain/shims:${HOME}/.safe-chain/bin:${PATH}"
# END FH SAFECHAIN PATH
