# ── Sane defaults ──────────────────────────────────────────────
export EDITOR="vim"
export VISUAL="$EDITOR"
export LANG="en_US.UTF-8"
export CLICOLOR=1

# ── History ────────────────────────────────────────────────────
export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=50000
export SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_VERIFY
setopt INC_APPEND_HISTORY EXTENDED_HISTORY

# ── Shell behavior ─────────────────────────────────────────────
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS NO_BEEP
setopt GLOB_DOTS NUMERIC_GLOB_SORT
# Agent shells snapshot this file; they need a literal `==` and unmatched globs like --include=*.py.
[[ -n $CLAUDECODE ]] && unsetopt EQUALS NOMATCH

# ── Completion ─────────────────────────────────────────────────
# Homebrew and third-party completion definitions must be added
# to FPATH before compinit runs.
if [[ -d /opt/homebrew/share/zsh/site-functions ]]; then
  FPATH="/opt/homebrew/share/zsh/site-functions:$FPATH"
fi

if [[ -d /opt/homebrew/share/zsh-completions ]]; then
  FPATH="/opt/homebrew/share/zsh-completions:$FPATH"
fi
FPATH="$HOME/.zfunc:$FPATH"
autoload -Uz compinit

# Rebuild the cache once per day; otherwise use the cached dump.
_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"

if [[ ! -f "$_zcompdump" || "$_zcompdump" -ot /opt/homebrew/share/zsh/site-functions ]]; then
  compinit -i -d "$_zcompdump"
else
  compinit -C -d "$_zcompdump"
fi

unset _zcompdump

# Completion behavior
setopt AUTO_LIST
setopt AUTO_MENU
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt MENU_COMPLETE

# Use a selectable completion menu
zstyle ':completion:*' menu select

# Case-insensitive and partial matching
zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-]=* r:|=*'

# Group results by category
zstyle ':completion:*:*:*:*:descriptions' format '%F{green}-- %d --%f'
zstyle ':completion:*:*:*:*:corrections' format '%F{yellow}-- %d (%e) --%f'
zstyle ':completion:*' group-name ''

# Show descriptions for flags and subcommands
zstyle ':completion:*' verbose yes
zstyle ':completion:*:options' description yes
zstyle ':completion:*:options' auto-description '%d'

# Complete hidden files without requiring the leading dot
_comp_options+=(globdots)

# Cache expensive completion results
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

# Completion list colours
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# npm command and package-script completion
[[ -r "$HOME/.config/zsh/npm-completion.zsh" ]] && \
  source "$HOME/.config/zsh/npm-completion.zsh"
