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

# Added by git-ai installer
if [[ -d "$HOME/.git-ai/bin" ]]; then
  export PATH="$HOME/.git-ai/bin:$PATH"
fi

if [[ -d "$HOME/.claude/dev-mods" ]]; then
  _mods=("$HOME/.claude/dev-mods"/*(N/))
  (( $#_mods )) && export CLAUDE_CODE_PLUGIN_DIRS="${(j.:.)_mods}"
  unset _mods
fi

# Agents define throwaway g()/t() helpers; a same-name alias is a zsh parse error.
[[ -n $CLAUDECODE ]] && unalias -m "*"
