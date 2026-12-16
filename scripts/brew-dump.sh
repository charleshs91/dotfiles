#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../lib/common.sh"

require_cmd brew

brewfile="$(repo_root)/macos/.Brewfile"

info "Dumping Homebrew packages to $brewfile"
brew bundle dump --force --file="$brewfile"
info "Done. Review changes with: git diff -- macos/.Brewfile"
