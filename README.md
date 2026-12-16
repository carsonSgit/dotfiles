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

`dots track <path>` moves a file or directory under `$HOME` into the matching path in this repo and symlinks it back. `dots status` shows git status.

`dots sync` never pushes `main`. When the checkout has changes, it runs gitleaks first and stops without committing if that finds anything. Otherwise it commits on a long-lived branch named `sync/<short-hostname>`. The commit happens in a separate git worktree, so the branch you have checked out, and the symlinks that point into it, stay as they are. The branch is created from `origin/main` when it is missing. After its pull request merges, or after the remote branch is deleted, the next sync starts that branch over from `origin/main`. The sync branch is pushed without force. If `gh` is installed and authenticated, an open PR for that branch is reused; otherwise `dots sync` opens one against `main` titled `dots sync: <hostname>`. If `gh` is missing or not logged in, the branch is still pushed and the compare URL is printed.

`./install.sh --autosync` runs that sync hourly. The agent's `PATH` includes `/opt/homebrew/bin` and `/usr/local/bin`, where Homebrew puts `git`, `gitleaks`, and `gh`. `gh` is in the `Brewfile`.
