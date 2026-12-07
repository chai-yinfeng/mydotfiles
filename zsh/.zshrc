# -----------------------------
# Basic editor and pager setup
# -----------------------------
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"

# Machine-specific settings live outside this repository.
if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi

# Make user-installed commands available before checking for integrations.
typeset -U path
for user_bin in "$HOME/.cargo/bin" "$HOME/go/bin" "$HOME/.local/bin"; do
  [[ -d "$user_bin" ]] && path=("$user_bin" $path)
done
unset user_bin

# Yazi's wrapper returns the last directory to this shell.
if command -v yazi >/dev/null 2>&1; then
  function y() {
    local tmp cwd
    tmp="$(mktemp -t 'yazi-cwd.XXXXXX')" || return
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [[ "$cwd" != "$PWD" && -d "$cwd" ]] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
  }
fi

# Herdr panes need Codex to run with --no-daemon, otherwise Herdr cannot
# track the session and approval hooks run outside the pane's process tree.
function codex() {
  if [[ -z "${HERDR_PANE_ID:-}${HC_TERMINAL_ID:-}" ]] || (( ${argv[(I)--no-daemon]} )); then
    command codex "$@"
    return
  fi
  case "${1-}" in
    resume|fork)
      local sub="$1"
      shift
      command codex "$sub" --no-daemon "$@"
      ;;
    agents|exec|e|review|login|logout|mcp|plugin|app-server|remote-control|app|completion|update|doctor|sandbox|debug|apply|a|queue|archive|delete|migrate-rollouts|migrate-nfs-db|unarchive|cloud|exec-server|features|help)
      command codex "$@"
      ;;
    *)
      command codex --no-daemon "$@"
      ;;
  esac
}

# -----------------------------
# History configuration
# HISTFILE: where command history is stored
# HISTSIZE: number of commands kept in memory
# SAVEHIST: number of commands written to HISTFILE
# -----------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

# -----------------------------
# History behavior
# HIST_IGNORE_DUPS: do not record an immediately repeated command
# HIST_IGNORE_ALL_DUPS: remove older duplicate entries
# SHARE_HISTORY: share history across multiple shell sessions
# EXTENDED_HISTORY: save timestamps in history
# -----------------------------
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY

# -----------------------------
# Shell usability options
# AUTO_CD: allow typing a directory name to cd into it
# INTERACTIVE_COMMENTS: allow comments in interactive shell
# -----------------------------
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS

# -----------------------------
# Completion system
# The local overlay may already initialize completion for tools such as NVM.
# -----------------------------
if (( ! $+functions[compdef] )); then
  autoload -Uz compinit
  compinit
fi

# -----------------------------
# Use Emacs-style keybindings
# -----------------------------
bindkey -e

# -----------------------------
# zoxide
# Keep cd muscle memory while adding history-based jumps.
# Example: cd project-name
# -----------------------------
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init --cmd cd zsh)"
fi

# Use familiar commands for interactive file viewing and directory listings.
if command -v bat >/dev/null 2>&1; then
  alias cat='bat'
elif command -v batcat >/dev/null 2>&1; then
  alias cat='batcat'
fi

if command -v eza >/dev/null 2>&1; then
  alias ls='eza'
fi

# -----------------------------
# Starship prompt
# Cross-shell prompt configuration
# -----------------------------
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# -----------------------------
# zsh-autosuggestions
# Shows command suggestions based on history
# -----------------------------
if [[ -n "${HOMEBREW_PREFIX:-}" && -r "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
elif [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
elif [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# -----------------------------
# zsh-syntax-highlighting
# Highlights commands before execution
# Keep this near the end of the file
# -----------------------------
if [[ -n "${HOMEBREW_PREFIX:-}" && -r "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
elif [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
