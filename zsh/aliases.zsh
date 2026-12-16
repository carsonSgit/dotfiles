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
