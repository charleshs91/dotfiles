#!/bin/bash

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)
source "${SCRIPT_DIR}/../lib/common.sh"

SHELL_CONFIG_FILE="$HOME/.bashrc"

APT_INSTALLS=(
  bat
  btop
  build-essential
  curl
  eza
  fd-find
  fzf
  git
  liquidprompt
  ripgrep
  stow
  wget
)

MISE_TOOLS=(
  atuin
  lazygit
  neovim
  tree-sitter
  zoxide
)

apt_install() {
  info "Installing apt packages: ${APT_INSTALLS[*]}"
  sudo apt-get update
  sudo apt-get install -y "${APT_INSTALLS[@]}"
}

install_mise() {
  if command -v mise > /dev/null 2>&1; then
    return
  fi

  info "Installing mise"
  sudo install -dm 755 /etc/apt/keyrings
  curl -fsSL https://mise.jdx.dev/gpg-key.pub \
    | sudo tee /etc/apt/keyrings/mise-archive-keyring.asc > /dev/null
  echo "deb [signed-by=/etc/apt/keyrings/mise-archive-keyring.asc] https://mise.jdx.dev/deb stable main" \
    | sudo tee /etc/apt/sources.list.d/mise.list > /dev/null
  sudo apt-get update
  sudo apt-get install -y mise
}

install_mise_tools() {
  local had_atuin=0
  if mise which atuin > /dev/null 2>&1; then
    had_atuin=1
  fi

  info "Installing mise tools: ${MISE_TOOLS[*]}"
  mise use -g "${MISE_TOOLS[@]}"

  # Import existing bash history only on first atuin install.
  if [[ "$had_atuin" -eq 0 && -s "$HOME/.bash_history" ]]; then
    mise exec -- atuin import bash || warn "atuin import bash failed"
  fi
}

install_bash_preexec() {
  # Required for atuin in bash.
  local target="$HOME/.bash-preexec.sh"
  if [[ -f "$target" ]]; then
    return
  fi

  info "Installing bash-preexec"
  curl -fsSL https://raw.githubusercontent.com/rcaloras/bash-preexec/master/bash-preexec.sh -o "$target"
}

append_line_if_missing() {
  local line="$1"

  if grep -qxF "$line" "$SHELL_CONFIG_FILE"; then
    return 1
  fi

  if [[ -s "$SHELL_CONFIG_FILE" && $(tail -c 1 "$SHELL_CONFIG_FILE") != "" ]]; then
    printf '\n' >> "$SHELL_CONFIG_FILE"
  fi

  printf '%s\n' "$line" >> "$SHELL_CONFIG_FILE"
}

main() {
  # Preserve any existing shell config and only add our source line once.
  touch "$SHELL_CONFIG_FILE"

  apt_install
  install_mise
  install_mise_tools
  install_bash_preexec

  if append_line_if_missing "source \"${SCRIPT_DIR}/bash_config.sh\""; then
    info "Shell config updated. Restart your shell or run: source '$SHELL_CONFIG_FILE'"
  else
    info "Shell config already sources bash_config.sh; left unchanged."
  fi
}

main "$@"
