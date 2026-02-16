# Minimal, portable zsh config for Debian/Ubuntu.

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

plugins=(git)
if [[ -s "$ZSH/oh-my-zsh.sh" ]]; then
  ZSH_THEME="robbyrussell"
  source "$ZSH/oh-my-zsh.sh"
fi

# Aliases
alias ll="ls -la"
alias gs="git status"
alias gd="git diff"
alias gl="git log --oneline --graph --decorate"

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt inc_append_history
setopt share_history

# Vi mode and key responsiveness
bindkey -v
export KEYTIMEOUT=1

# fzf (Debian paths)
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[[ -r /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
[[ -r "$HOME/.fzf.zsh" ]] && source "$HOME/.fzf.zsh"

# Ensure Ctrl-R / Ctrl-T work in vi insert + normal mode (no-op if widgets missing).
bindkey -M viins '^R' fzf-history-widget 2>/dev/null
bindkey -M vicmd '^R' fzf-history-widget 2>/dev/null
bindkey -M viins '^T' fzf-file-widget 2>/dev/null
bindkey -M vicmd '^T' fzf-file-widget 2>/dev/null

# Machine-local overrides (tokens, kubeconfigs, host-specific aliases).
if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi
