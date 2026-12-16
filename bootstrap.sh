#!/usr/bin/env bash
# Clone (or update) this repo and run install.sh.
#   curl -fsSL https://raw.githubusercontent.com/carsonSgit/dotfiles/main/bootstrap.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/carsonSgit/dotfiles/main/bootstrap.sh | bash -s -- --brew
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-${HOME}/dotfiles}"
# Expand a leading ~/ so a literal DOTFILES_DIR value with that prefix still works.
tilde=$'\176'
if [[ ${DOTFILES_DIR} == "${tilde}" ]]; then
  DOTFILES_DIR="${HOME}"
elif [[ ${DOTFILES_DIR} == "${tilde}/"* ]]; then
  DOTFILES_DIR="${HOME}/${DOTFILES_DIR:2}"
fi
REPO_URL="https://github.com/carsonSgit/dotfiles.git"

if [[ -d "${DOTFILES_DIR}/.git" ]]; then
  git -C "${DOTFILES_DIR}" pull --ff-only
elif [[ -e "${DOTFILES_DIR}" ]]; then
  printf 'Refusing to clone into %s: path exists and is not a git checkout\n' "${DOTFILES_DIR}" >&2
  exit 1
else
  mkdir -p "$(dirname "${DOTFILES_DIR}")"
  git clone "${REPO_URL}" "${DOTFILES_DIR}"
fi

export DOTFILES_DIR
exec "${DOTFILES_DIR}/install.sh" "$@"
