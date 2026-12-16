# ═══════════════════════════════════════════════════════════════
#  ~/.zshrc — dev environment
#  Run `cheat` anytime to see every alias & shortcut.
# ═══════════════════════════════════════════════════════════════

# ── PATH ───────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# ── Homebrew ───────────────────────────────────────────────────
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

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
# ═══════════════════════════════════════════════════════════════
#  Tool integrations
# ═══════════════════════════════════════════════════════════════
command -v starship >/dev/null && eval "$(starship init zsh)"
[[ -z $CLAUDECODE ]] && command -v zoxide >/dev/null && eval "$(zoxide init zsh --cmd cd)"   # cd is now smart
command -v fzf      >/dev/null && source <(fzf --zsh) 2>/dev/null

# fzf look & feel (green)
export FZF_DEFAULT_OPTS="
  --height 45% --layout reverse --border rounded --info inline
  --color=fg:#2d322c,bg:-1,hl:#2e7d32
  --color=fg+:#1b5e20,bg+:#c8e6c9,hl+:#2e7d32
  --color=info:#43a047,prompt:#2e7d32,pointer:#2e7d32
  --color=marker:#b7791f,spinner:#43a047,header:#6b726b"
command -v fd >/dev/null && export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# bat theme
export BAT_THEME="GitHub"

# ── Plugins (loaded last) ──────────────────────────────────────
BREW_PREFIX="$(brew --prefix 2>/dev/null)"
[[ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#9aa79a"
[[ -f "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# ═══════════════════════════════════════════════════════════════
#  Aliases  (run `cheat` to list these)
# ═══════════════════════════════════════════════════════════════

# Agents read ls/cat/grep/find/du output; keep the real tools there.
if [[ -z $CLAUDECODE ]]; then
  # ── Listing (eza replaces ls) ──────────────────────────────────
  if command -v eza >/dev/null; then
    alias ls='eza --group-directories-first --icons=auto'
    alias l='eza -1 --icons=auto'
    alias ll='eza -lh --group-directories-first --icons=auto --git'
    alias la='eza -lah --group-directories-first --icons=auto --git'
    alias lt='eza --tree --level=2 --icons=auto'
    alias ltt='eza --tree --level=4 --icons=auto'
  fi

  # ── Viewing (bat replaces cat) ─────────────────────────────────
  if command -v bat >/dev/null; then
    alias cat='bat --paging=never'
    alias catp='bat -pp'              # plain, no decorations
    export PAGER="less"
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  fi

  # ── Search ─────────────────────────────────────────────────────
  command -v rg >/dev/null && alias grep='rg'      # \grep for the original
  command -v fd >/dev/null && alias find='fd'      # \find for the original

  # ── System monitors ────────────────────────────────────────────
  command -v btop >/dev/null && { alias top='btop'; alias htop='btop'; }
  command -v dust >/dev/null && alias du='dust'
  command -v duf  >/dev/null && alias df='duf'
fi

# ── Git ────────────────────────────────────────────────────────
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gco='git checkout'
alias gsw='git switch'
alias gb='git branch'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gla='git log --oneline --graph --decorate --all'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull'
alias gf='git fetch --all --prune'
alias gst='git stash'
alias gstp='git stash pop'
command -v lazygit >/dev/null && alias lg='lazygit'

# ── File manager / navigation ──────────────────────────────────
command -v yazi >/dev/null && alias fm='yazi'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
mkcd(){ mkdir -p "$1" && cd "$1"; }

# ── Misc handy ─────────────────────────────────────────────────
alias reload='exec zsh'
alias zrc='${EDITOR} ~/.zshrc'
alias path='echo $PATH | tr ":" "\n"'
alias myip='curl -s ifconfig.me; echo'
alias ports='lsof -iTCP -sTCP:LISTEN -n -P'
alias serve='python3 -m http.server'
command -v tldr >/dev/null && alias help='tldr'
command -v glab >/dev/null && alias gll='glab'
alias t='tmux'
alias ta='tmux attach || tmux new'

# ── fzf-powered helpers ────────────────────────────────────────
# fcd: fuzzy-jump into a directory
fcd() { local d; d=$(fd --type d --hidden --exclude .git | fzf) && cd "$d"; }
# fe: fuzzy-find a file and open in $EDITOR
fe()  { local f; f=$(fzf --preview 'bat --color=always {}') && ${EDITOR} "$f"; }
# fkill: fuzzy-pick a process to kill
fkill(){ local p; p=$(ps -ef | sed 1d | fzf | awk '{print $2}') && kill -"${1:-9}" "$p"; }

# ═══════════════════════════════════════════════════════════════
#  cheat — print this environment's aliases & shortcuts
# ═══════════════════════════════════════════════════════════════
cheat() {
  cat <<'EOF'
 DEV ENVIRONMENT CHEAT SHEET  (run: cheat)
─────────────────────────────────────────────────────────────
 LISTING                      VIEWING / SEARCH
   ls   eza (icons)            cat   bat (syntax hl)
   ll   long + git             catp  bat plain
   la   long + hidden          grep  ripgrep (rg)
   lt   tree (2 lvl)           find  fd
   ltt  tree (4 lvl)           help  tldr <cmd>

 NAVIGATION                   GIT
   cd <name>  smart-jump (z)   g gs ga gc gcm  basics
   .. ... ....  up N dirs      gd gds   diff / staged
   fcd  fuzzy cd               gl gla   log graph
   fe   fuzzy edit             gp gpl gpf  push/pull/force
   mkcd make+enter dir         lg    lazygit (TUI)
                               gll   glab (GitLab CLI)
 SYSTEM                       TMUX
   top   btop                  t     tmux
   du    dust                  ta    attach-or-new
   df    duf                   prefix = Ctrl-a
   ports listening ports       prefix |  split vertical
   fkill fuzzy kill            prefix -  split horizontal
                               prefix r  reload config
 MISC
   reload  restart zsh    serve  http server here
   myip    public IP      fm     yazi file manager
   path    show PATH      zrc    edit .zshrc

 Originals always available with a backslash:  \ls  \cat  \grep  \find
─────────────────────────────────────────────────────────────
EOF
}

# ── Greeting (fastfetch on new interactive shell) ──────────────
if command -v fastfetch >/dev/null && [[ -o interactive ]] && [[ -z "$TMUX" ]] && [[ -z $CLAUDECODE ]]; then
  fastfetch
fi

export NVM_DIR="$HOME/.nvm"
# Sourcing nvm.sh costs ~0.9 s per shell: put the default node on PATH and load nvm on first call.
# Read the default alias only when it exists; otherwise fall through to nvm.sh.
if [[ -r "$NVM_DIR/alias/default" ]]; then
  _nvm_bin=("$NVM_DIR"/versions/node/v$(<"$NVM_DIR/alias/default")*/bin(N[-1]))
else
  _nvm_bin=()
fi
if (( $#_nvm_bin )); then
  path=($_nvm_bin $path)
  nvm() { unfunction nvm; \. "$NVM_DIR/nvm.sh"; \. "$NVM_DIR/bash_completion"; nvm "$@"; }
else
  \. "$NVM_DIR/nvm.sh"
fi
unset _nvm_bin
export PATH="/opt/homebrew/opt/gawk/libexec/gnubin:$PATH"

# Generic toolchain paths. These only apply when the install directory exists.
if [[ -d "$HOME/go/bin" ]]; then
  export PATH="$HOME/go/bin:$PATH"
fi

if [[ -d /opt/homebrew/opt/openjdk@21/bin ]]; then
  export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
fi

if [[ -d "$HOME/.bun" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
  [[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
fi

[ -f ~/.zshrc.local ] && source ~/.zshrc.local
