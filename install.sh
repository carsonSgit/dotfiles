#!/usr/bin/env bash
# Symlink this repo's macOS configs into $HOME.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUN_BREW=0

usage() {
  cat <<'EOF'
Usage: install.sh [--brew]

Symlink configs from this repo into the home directory. An existing
target that is not already a symlink is moved to <path>.bak.<timestamp>
first. Missing parent directories are created.

~/.zshrc.local is copied from zsh/.zshrc.local.example when it is
absent. That file is never symlinked.

  --brew    run `brew bundle` with this repo's Brewfile after linking
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brew)
      RUN_BREW=1
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
    shift
done

if [[ "${RUN_BREW}" -eq 1 ]] && ! command -v brew >/dev/null 2>&1; then
  printf 'brew is not installed; rerun without --brew or install Homebrew first\n' >&2
  exit 1
fi

link_file() {
  local src="$1"
  local dest="$2"
  local current backup stamp

  if [[ ! -f "$src" ]]; then
    printf 'Missing source file: %s\n' "$src" >&2
    exit 1
  fi

  mkdir -p "$(dirname "$dest")"

  if [[ -L "$dest" ]]; then
    current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then
      return 0
    fi
    ln -sfn "$src" "$dest"
    printf 'Updated %s -> %s\n' "$dest" "$src"
    return 0
  fi

  if [[ -e "$dest" ]]; then
    stamp="$(date +%Y%m%d%H%M%S)"
    backup="${dest}.bak.${stamp}"
    if [[ -e "$backup" ]]; then
      backup="${backup}.$$"
    fi
    mv "$dest" "$backup"
    printf 'Backed up %s -> %s\n' "$dest" "$backup"
  fi

  ln -s "$src" "$dest"
  printf 'Linked %s -> %s\n' "$dest" "$src"
}

link_file "${REPO_ROOT}/zsh/.zshrc" "${HOME}/.zshrc"
link_file "${REPO_ROOT}/git/.gitconfig-carsonSgit" "${HOME}/.gitconfig-carsonSgit"
link_file "${REPO_ROOT}/git/ignore" "${HOME}/.config/git/ignore"
link_file "${REPO_ROOT}/tmux/.tmux.conf" "${HOME}/.tmux.conf"
link_file "${REPO_ROOT}/ghostty/config" "${HOME}/.config/ghostty/config"
link_file "${REPO_ROOT}/bat/config" "${HOME}/.config/bat/config"
link_file "${REPO_ROOT}/kero/config" "${HOME}/.config/kero/config"
link_file "${REPO_ROOT}/kero/config.toml" "${HOME}/.config/kero/config.toml"
link_file "${REPO_ROOT}/starship.toml" "${HOME}/.config/starship.toml"
link_file "${REPO_ROOT}/fastfetch/config.jsonc" "${HOME}/.config/fastfetch/config.jsonc"
link_file "${REPO_ROOT}/vscode/settings.json" "${HOME}/Library/Application Support/Code/User/settings.json"
link_file "${REPO_ROOT}/vscode/keybindings.json" "${HOME}/Library/Application Support/Code/User/keybindings.json"

local_rc="${HOME}/.zshrc.local"
example="${REPO_ROOT}/zsh/.zshrc.local.example"
if [[ ! -e "${local_rc}" && ! -L "${local_rc}" ]]; then
  cp "${example}" "${local_rc}"
  printf 'Copied %s -> %s\n' "${example}" "${local_rc}"
fi

if [[ "${RUN_BREW}" -eq 1 ]]; then
  brew bundle --file "${REPO_ROOT}/Brewfile"
fi
