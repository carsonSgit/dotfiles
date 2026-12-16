# ~/.zshrc — sources the modules in this directory, then ~/.zshrc.local.
# Module order matches the previous single-file startup.

# Prefer DOTFILES_DIR when it is set. Otherwise follow the symlink that
# installed this file so a clone living anywhere still finds its modules.
if [[ -n ${DOTFILES_DIR:-} && -d ${DOTFILES_DIR}/zsh ]]; then
  ZSH_DOTS=${DOTFILES_DIR}/zsh
else
  _zshrc_src=${(%):-%x}
  if [[ -L ${_zshrc_src} ]]; then
    _zshrc_src=$(readlink ${_zshrc_src})
  fi
  ZSH_DOTS=${_zshrc_src:A:h}
  unset _zshrc_src
fi
export DOTFILES_DIR=${DOTFILES_DIR:-${ZSH_DOTS:h}}

for _mod in paths completion prompt aliases functions tools; do
  source "${ZSH_DOTS}/${_mod}.zsh"
done
unset _mod ZSH_DOTS

[ -f ~/.zshrc.local ] && source ~/.zshrc.local
