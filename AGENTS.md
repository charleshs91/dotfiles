# Repository Guidelines

## Project Overview
Personal dotfiles for macOS (zsh, WezTerm, tmux, herdr, Homebrew), Debian/LXC (bash, apt, mise), and a shared LazyVim-based Neovim config. GNU Stow links them into `$HOME`.

## Architecture & Data Flow
`make <target>` → `scripts/*.sh` or `debian/install.sh` → each sources `lib/common.sh` → `cd "$(repo_root)"` → `stow --restow -S <pkg> -t "$HOME"`.

- **Stow packages** mirror `$HOME` exactly: `macos/.zshrc` → `~/.zshrc`, `neovim/.config/nvim/` → `~/.config/nvim/`. To add a dotfile, put it at its `$HOME`-relative path inside the package.
- **Debian does not stow shell config.** `debian/install.sh` installs apt/mise tools and appends one `source .../debian/bash_config.sh` line to `~/.bashrc`. Only `neovim` gets stowed there.
- **Neovim**: `init.lua` → `lua/config/lazy.lua` bootstraps lazy.nvim, imports LazyVim and its extras, then `{ import = "plugins" }`. Extras are listed in `lazy.lua`, not in `lazyvim.json`.
- **WezTerm**: `wezterm.lua` requires sibling modules (`background.lua`, `keymaps.lua`, `actions.lua`). Each module exposes `setup(config)`.
- tmux, herdr, and WezTerm all use a `ctrl+s` prefix. Keep it consistent.

## Key Directories
- `macos/`: Stow package for macOS (`.zshrc`, `.zprofile`, `.tmux.conf`, `.gitconfig`, `.Brewfile`, `.config/{wezterm,herdr,zsh,git}`).
- `neovim/.config/nvim/`: Stow package for the LazyVim config (`lua/config/`, `lua/plugins/`).
- `debian/`: Debian installer plus bash config and aliases (not a Stow package).
- `scripts/`: scripts behind the Make targets. `lib/common.sh` holds the shared Bash helpers.
- `delta/`, `git-fuzzy/`: external clones from `make setup`. They are gitignored. Never edit them.

## Development Commands
```bash
make help      # list targets
make setup     # clone delta + git-fuzzy (skips existing clones)
make neovim    # stow neovim; refuses if ~/.config/nvim is a real directory
make macos     # setup + neovim + stow macos
make debian    # debian/install.sh, then make neovim
make doctor    # check required (git stow zsh nvim) and optional tools
make check     # stow dry-run (-n -v) for macos + neovim
HOME=$(mktemp -d) make check     # safe dry-run, as CI runs it
brew bundle --file=macos/.Brewfile
```

## Code Conventions & Common Patterns
- **Bash scripts**: use `#!/bin/bash` and `set -euo pipefail`, then `source "$(dirname "$0")/../lib/common.sh"`. Use `info`/`warn`/`error` for logging, `require_cmd` for prerequisites, and `repo_root` instead of `$PWD`.
- **Scripts must be idempotent**:
  - Use `stow --restow`.
  - Guard clones with `clone_if_missing`.
  - Run `grep -qxF` before appending to rc files. Never overwrite `~/.bashrc`.
  - Wrap PATH edits in `case ":$PATH:" in *":$X:"*) ;; *) ... esac` (see `macos/.zprofile`).
  - For aliases, use the `alias_if_exists` guard (`debian/aliases.sh`).
- **Safety guards**: never clobber real user directories. Follow the `is_existing_non_symlink_dir` check in `scripts/neovim.sh`.
- **Neovim plugin files**: one spec per file in `lua/plugins/`, each returning `{ "author/repo", opts = {...} }`.
  - `extend-<plugin>.lua` tweaks a plugin LazyVim already ships (e.g. `extend-lspconfig.lua`).
  - `<plugin>.lua` adds a new plugin (e.g. `gitsigns.lua`).
- **Formatting** (`.editorconfig`):
  - 2-space indent, LF, UTF-8, trailing whitespace trimmed, final newline.
  - `Makefile` uses tabs.
  - Lua follows StyLua (`neovim/.config/nvim/stylua.toml`): spaces, width 2, 120 columns.
- `macos/.tmux.conf`: the TPM bootstrap must stay the last line. In `macos/.zshrc`, tool-generated blocks go at the bottom.

## Important Files
- `Makefile`, `lib/common.sh`, `scripts/{check,doctor,neovim,macos,clone-repos}.sh`
- `debian/install.sh`, `debian/bash_config.sh`
- `macos/.stow-local-ignore`: regex list of paths Stow must not link (`.DS_Store`, `lazy-lock.json`)
- `.gitignore`: ignores `lazy-lock.json`, `lazyvim.json`, `delta`, `git-fuzzy`
- `neovim/.config/nvim/lua/config/lazy.lua`: plugin and extras entry point
- `.github/workflows/ci.yml`

## Runtime/Tooling Preferences
- Bash for scripts, zsh + Oh My Zsh + Powerlevel10k on macOS, bash + liquidprompt on Debian.
- Homebrew on macOS. apt + `mise` on Debian (mise manages neovim, atuin, lazygit, zoxide, tree-sitter).
- Scripts need `git`, `stow`, and a git checkout, because `repo_root` uses `git rev-parse`.

## Testing & QA
There is no unit test suite. Run these locally before committing:
```bash
bash -n lib/*.sh scripts/*.sh debian/*.sh
shellcheck lib/*.sh scripts/*.sh debian/*.sh macos/.config/herdr/scripts/review-toggle.sh
stylua --check neovim/.config/nvim macos/.config/wezterm
zsh -n macos/.zshrc macos/.zprofile macos/.zshenv macos/.config/zsh/*.sh
HOME=$(mktemp -d) make check
```

CI jobs (`ci.yml`):
- **lint**: bash -n, ShellCheck, StyLua, actionlint.
- **stow**: `make check` against an empty `$HOME`.
- **debian**: in a `debian:stable` container, runs `make debian` twice to prove idempotency (exactly one `.bashrc` source line, existing content kept), checks tools are on PATH, and runs a headless `nvim +Lazy! sync` smoke test.
- **macos**: manual `workflow_dispatch` only, so macOS breakage can slip through.

Markdownlint (`neovim/.config/nvim/markdownlint-cli2.yaml`) runs only inside Neovim, not in CI. `.shellcheckrc` sets `source-path=SCRIPTDIR` so ShellCheck can follow relative `source` calls.
