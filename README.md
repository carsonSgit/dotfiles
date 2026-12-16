# dotfiles

macOS configs for zsh, git, tmux, Ghostty, Starship, bat, fastfetch, Kero, and VS Code. Homebrew packages are listed in `Brewfile`. Windows-era WezTerm, Nushell, and Starship configs are kept in `legacy/windows/`.

```sh
./install.sh
```

`./install.sh --brew` also runs `brew bundle`.

`zsh/.zshrc` sources `~/.zshrc.local` when that file exists. The installer copies `zsh/.zshrc.local.example` to `~/.zshrc.local` only if it is missing, and it copies the file rather than symlinking it. Put machine-local tokens and PATH entries there. `.zshrc.local` is gitignored.
