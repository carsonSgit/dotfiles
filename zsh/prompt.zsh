# ═══════════════════════════════════════════════════════════════
#  Tool integrations
# ═══════════════════════════════════════════════════════════════
command -v starship >/dev/null && eval "$(starship init zsh)"
[[ -z $CLAUDECODE ]] && command -v zoxide >/dev/null && eval "$(zoxide init zsh --cmd cd)"   # cd is now smart
command -v fzf      >/dev/null && source <(fzf --zsh) 2>/dev/null

# fzf look & feel (green)
export FZF_DEFAULT_OPTS="
  --height 45% --layout reverse --border rounded --info inline
  --color=fg:-1,bg:-1,hl:2,fg+:-1:bold,bg+:-1,hl+:2:bold
  --color=info:8,prompt:2,pointer:2,marker:3,spinner:2,header:8,border:8"
command -v fd >/dev/null && export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# bat theme
export BAT_THEME="ansi"

# ── Plugins (loaded last) ──────────────────────────────────────
BREW_PREFIX="$(brew --prefix 2>/dev/null)"
[[ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#9aa79a"
[[ -f "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
