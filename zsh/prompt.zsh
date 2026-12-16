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
