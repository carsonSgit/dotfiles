#!/usr/bin/env bash
# Symlink this repo's macOS configs into $HOME.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR="${REPO_ROOT}"
RUN_BREW=0
RUN_AUTOSYNC=0
RUN_CLAUDE=0

usage() {
  cat <<'EOF'
Usage: install.sh [--brew] [--autosync] [--claude]

Symlink configs from this repo into the home directory. An existing
target that is not already a symlink is moved to <path>.bak.<timestamp>
first. Missing parent directories are created.

~/.zshrc.local is copied from zsh/.zshrc.local.example when it is
absent. That file is never symlinked.

Each directory in ai/claude/skills/ is symlinked to ~/.claude/skills/<name>.
Existing skills that this repo does not manage are left alone.

  --brew       run `brew bundle` with this repo's Brewfile after linking
  --autosync   install and load the hourly dots sync launchd agent
  --claude     run claude/claudeconfig.sh --role home (off unless you pass this)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brew)
      RUN_BREW=1
      ;;
    --autosync)
      RUN_AUTOSYNC=1
      ;;
    --claude)
      RUN_CLAUDE=1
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
link_file "${REPO_ROOT}/cursor/settings.json" "${HOME}/Library/Application Support/Cursor/User/settings.json"
link_file "${REPO_ROOT}/zed/settings.json" "${HOME}/.config/zed/settings.json"
link_file "${REPO_ROOT}/claude/keybindings.json" "${HOME}/.claude/keybindings.json"
link_file "${REPO_ROOT}/cmux/cmux.json" "${HOME}/.config/cmux/cmux.json"
link_file "${REPO_ROOT}/cmux/menu.txt" "${HOME}/.config/cmux/menu.txt"
link_file "${REPO_ROOT}/bin/dots" "${HOME}/.local/bin/dots"

skills_src="${REPO_ROOT}/ai/claude/skills"
skills_dest="${HOME}/.claude/skills"
mkdir -p "${skills_dest}"
shopt -s nullglob
for skill_dir in "${skills_src}"/*/; do
  skill_name="$(basename "${skill_dir}")"
  skill_link="${skills_dest}/${skill_name}"
  if [[ -L ${skill_link} ]]; then
    current="$(readlink "${skill_link}")"
    if [[ ${current} == "${skill_dir%/}" || ${current} == "${skill_dir}" ]]; then
      continue
    fi
    ln -sfn "${skill_dir%/}" "${skill_link}"
    printf 'Updated %s -> %s\n' "${skill_link}" "${skill_dir%/}"
  elif [[ -e ${skill_link} ]]; then
    printf 'Leaving existing skill alone: %s\n' "${skill_link}"
  else
    ln -s "${skill_dir%/}" "${skill_link}"
    printf 'Linked %s -> %s\n' "${skill_link}" "${skill_dir%/}"
  fi
done
shopt -u nullglob

rules_dest="${HOME}/.claude/rules"
mkdir -p "${rules_dest}"
shopt -s nullglob
for rule in "${REPO_ROOT}/claude/rules/"*.md; do
  rule_name="$(basename "${rule}")"
  rule_link="${rules_dest}/${rule_name}"
  if [[ -L ${rule_link} ]]; then
    current="$(readlink "${rule_link}")"
    if [[ ${current} == "${rule}" ]]; then
      continue
    fi
    ln -sfn "${rule}" "${rule_link}"
    printf 'Updated %s -> %s\n' "${rule_link}" "${rule}"
  elif [[ -e ${rule_link} ]]; then
    printf 'Leaving existing rule alone: %s\n' "${rule_link}"
  else
    ln -s "${rule}" "${rule_link}"
    printf 'Linked %s -> %s\n' "${rule_link}" "${rule}"
  fi
done
shopt -u nullglob

local_rc="${HOME}/.zshrc.local"
example="${REPO_ROOT}/zsh/.zshrc.local.example"
if [[ ! -e "${local_rc}" && ! -L "${local_rc}" ]]; then
  cp "${example}" "${local_rc}"
  printf 'Copied %s -> %s\n' "${example}" "${local_rc}"
fi

if [[ "${RUN_AUTOSYNC}" -eq 1 ]]; then
  agent_dir="${HOME}/Library/LaunchAgents"
  log_dir="${HOME}/Library/Logs"
  plist_dest="${agent_dir}/com.carsonsgit.dots-sync.plist"
  mkdir -p "${agent_dir}" "${log_dir}"
  sed \
    -e "s|__HOME__|${HOME}|g" \
    -e "s|__DOTFILES_DIR__|${REPO_ROOT}|g" \
    "${REPO_ROOT}/macos/com.carsonsgit.dots-sync.plist" >"${plist_dest}"
  printf 'Installed %s\n' "${plist_dest}"
  if command -v launchctl >/dev/null 2>&1; then
    launchctl bootout "gui/$(id -u)/com.carsonsgit.dots-sync" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "${plist_dest}"
    printf 'Loaded com.carsonsgit.dots-sync\n'
  else
    printf 'launchctl is not available; the agent plist is installed but not loaded\n'
  fi
fi

if [[ "${RUN_CLAUDE}" -eq 1 ]]; then
  "${REPO_ROOT}/claude/claudeconfig.sh" --role home
fi

if command -v lefthook >/dev/null 2>&1; then
  (cd "${REPO_ROOT}" && lefthook install)
fi

if [[ "${RUN_BREW}" -eq 1 ]]; then
  brew bundle --file "${REPO_ROOT}/Brewfile"
  if command -v lefthook >/dev/null 2>&1; then
    (cd "${REPO_ROOT}" && lefthook install)
  fi
fi
