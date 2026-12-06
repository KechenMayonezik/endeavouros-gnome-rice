# ============================================================================
# Zsh Configuration — EndeavourOS GNOME Rice (SimpleDark)
# ============================================================================

# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

# Navigation & Completion
setopt AUTO_CD
autoload -Uz compinit
compinit -d ~/.zcompdump
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Keybindings (Emacs-style + Home/End/Delete)
bindkey -e
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Aliases
alias ls='eza --icons=auto --group-directories-first'
alias ll='eza -la --icons=auto --group-directories-first'
alias cat='bat --paging=never'
alias ff='fastfetch'
alias update='yay -Syu'
alias cls='clear'

# Environment
export EDITOR="nano"
export VISUAL="nano"
export PATH="$HOME/.local/bin:$PATH"

# Zsh Autosuggestions (installed via pacman/yay)
if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#5c6066'
fi

# Zsh Syntax Highlighting (installed via pacman/yay)
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    ZSH_HIGHLIGHT_STYLES[command]='fg=#9aa078'
    ZSH_HIGHLIGHT_STYLES[builtin]='fg=#9aa078'
    ZSH_HIGHLIGHT_STYLES[alias]='fg=#9aa078'
    ZSH_HIGHLIGHT_STYLES[function]='fg=#9aa078'
    ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#cc6666'
    ZSH_HIGHLIGHT_STYLES[path]='fg=#8ca6a6,underline'
    ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#c4a96e'
    ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#c4a96e'
fi

# Starship Prompt
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi
