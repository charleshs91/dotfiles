#!/usr/bin/env bash

script_dir() {
  cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd
}

source_if_exists() {
  # shellcheck disable=SC1090 # caller passes the path
  [[ -f "$1" ]] && source "$1"
}

prepend_path() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1${PATH:+:$PATH}" ;;
  esac
}

DEBIAN_DIR="$(script_dir)"

prepend_path "$HOME/.local/bin"

# mise (first: provides atuin, zoxide, nvim, lazygit)
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

# Atuin
source_if_exists "$HOME/.bash-preexec.sh"
source_if_exists "$HOME/.atuin/bin/env"
if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init bash --disable-up-arrow)"
fi

# zoxide
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init --cmd j bash)"
fi

# liquidprompt
source_if_exists "/usr/share/liquidprompt/liquidprompt"

# custom aliases
source_if_exists "$DEBIAN_DIR/aliases.sh"
