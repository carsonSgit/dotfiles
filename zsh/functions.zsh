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
