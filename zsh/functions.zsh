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

# k: searchable menu of cmux keybinds and CLI tools (rows in ~/.config/cmux/menu.txt).
# Fails when nothing was picked to run, so the Cmd+/ tab can close itself.
k() {
  local row kind cmd
  row=$(awk -F'|' '{printf "%s|%s|%-4s  %-30s  %s\n", $1, $2, ($1=="key" ? "key" : "tool"), $2, $3}' ~/.config/cmux/menu.txt |
    fzf --delimiter='|' --with-nth=3 --height=100% --query="$*" \
      --header='Type to search. Enter runs a tool. Esc closes.') || return 1
  kind=${row%%|*} cmd=${${row#*|}%%|*}
  case $kind in
    run) print -s -- "$cmd"; eval "$cmd"; return 0 ;;
    type) print -z -- "$cmd " ;;
    *) return 1 ;;
  esac
}

awsp() {
  [[ -n $1 ]] || { aws configure list-profiles; return 1; }
  export AWS_PROFILE=$1
  aws sts get-caller-identity >/dev/null 2>&1 || aws sso login --profile "$1"
}

# Name each Claude session "{ticket} {branch topic}", e.g. feature/abc-1493/add-search -> "1493 add search".
claude() {
  local arg
  for arg in "$@"; do
    case "$arg" in -n|--name|--name=*|-r|--resume|--resume=*|-c|--continue|-p|--print) command claude "$@"; return ;; esac
  done
  local branch ticket topic
  branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  if [[ "$branch" =~ '[A-Za-z]+-([0-9]+)[/_-]?(.*)$' ]]; then
    ticket=$match[1]
    topic=${${match[2]##*/}//[-_]/ }
    command claude -n "$ticket ${topic:-${PWD:t}}" "$@"
  else
    command claude "$@"
  fi
}
