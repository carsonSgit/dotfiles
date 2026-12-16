# dotfiles

macOS configs for zsh, git, tmux, Ghostty, Starship, bat, fastfetch, Kero, and VS Code. Homebrew packages are listed in `Brewfile`. Windows-era WezTerm, Nushell, and Starship configs are kept in `legacy/windows/`.

```sh
curl -fsSL https://raw.githubusercontent.com/carsonSgit/dotfiles/main/bootstrap.sh | bash
```

That clones the repo to `~/dotfiles` (or `$DOTFILES_DIR`) and runs `install.sh`. Pass flags with `bash -s --`, for example `--brew` or `--autosync`.

`./install.sh` symlinks each config into `$HOME`, including `~/.local/bin/dots`. `./install.sh --brew` also runs `brew bundle`. `./install.sh --autosync` installs an hourly launchd agent that runs `dots sync`.

`zsh/.zshrc` is a short loader. It finds `zsh/` from `$DOTFILES_DIR` or from the `~/.zshrc` symlink, sources `paths.zsh`, `completion.zsh`, `prompt.zsh`, `aliases.zsh`, `functions.zsh`, and `tools.zsh` in that order, then `~/.zshrc.local`. The installer copies `zsh/.zshrc.local.example` to `~/.zshrc.local` only if it is missing, and it copies the file rather than symlinking it. Put machine-local tokens and PATH entries there. `.zshrc.local` is gitignored.

Ghostty reads `~/.config/ghostty/local.conf` when that file exists (`config-file = ?local.conf`).

Personal Claude skills live in `ai/claude/skills/<name>/`. The installer symlinks each of those directories to `~/.claude/skills/<name>` and does not change skills it does not manage.

`dots track <path>` moves a file or directory under `$HOME` into the matching path in this repo and symlinks it back. `dots status` shows git status. `dots sync` does nothing when the tree is clean. Otherwise it runs gitleaks and, only if that is clean, commits, pulls with rebase, and pushes.
