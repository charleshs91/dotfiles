# dotfiles

Configs live in this repo and are symlinked into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/),
so they stay version-controlled and easy to sync across machines.

## Layout

- `macos/`: Stow package for shell, Git, tmux, WezTerm, Homebrew, and zsh config.
- `neovim/`: Stow package for `~/.config/nvim`.
- `debian/`: Debian/LXC bootstrap (tools via apt/mise, bash config).
- `scripts/`, `lib/`: automation and shared Bash helpers.
- `delta/`, `git-fuzzy/`: external repos cloned by `make setup`.

## Quick start

```bash
git clone https://github.com/charleshs91/dotfiles.git ~/dotfiles && cd ~/dotfiles
make check   # dry-run stow; reports conflicts with existing files
```

macOS (requires `brew install stow`):

```bash
make macos
```

Debian (LXC), installs stow itself:

```bash
make debian
```

`make debian` installs tools (apt, mise, atuin, zoxide, Neovim AppImage), adds a line to `~/.bashrc`
that sources `debian/bash_config.sh`, and links the Neovim config. It is safe to rerun and never
overwrites `~/.bashrc`.

## Make targets

| Target   | Description                                  |
| -------- | -------------------------------------------- |
| `help`   | List targets                                 |
| `setup`  | Clone external repos (`delta`, `git-fuzzy`)  |
| `neovim` | Install and link Neovim config               |
| `macos`  | `setup` + `neovim` + macOS symlinks          |
| `debian` | Debian tools + bash config + `neovim`        |
| `doctor` | Check required and optional tools            |
| `check`  | Dry-run stow operations                      |

## Manual stow

Link a package (`macos` or `neovim`):

```bash
stow -d ./macos -t "$HOME" -S .
```

Unlink:

```bash
stow -d ./macos -t "$HOME" -D .
```

To keep files out of `$HOME`, list them in the package's own `.stow-local-ignore`
(e.g. `macos/.stow-local-ignore`).

## Notes

`~/.config/git/ignore` is a global `.gitignore` applied to every repository.
See [GitHub's guide](https://docs.github.com/en/get-started/git-basics/ignoring-files#configuring-ignored-files-for-all-repositories-on-your-computer).
