SHELL := /bin/bash

.PHONY: help setup macos debian neovim doctor check brew-dump

help:
	@echo "Usage: make <target>"
	@echo "Targets:"
	@echo "  help    - Show this help message"
	@echo "  setup   - Clone required repositories"
	@echo "  neovim  - Install Neovim configuration"
	@echo "  macos   - Install symlinks for macOS environment"
	@echo "  debian  - Install tools and bash config on Debian (LXC)"
	@echo "  doctor  - Check required tools and config"
	@echo "  check   - Dry-run stow operations"
	@echo "  brew-dump - Dump installed Homebrew packages to macos/.Brewfile"

setup:
	bash scripts/clone-repos.sh

macos: setup neovim
	bash scripts/macos.sh

debian:
	bash debian/install.sh
	$(MAKE) neovim

neovim:
	bash scripts/neovim.sh

doctor:
	bash scripts/doctor.sh

check:
	bash scripts/check.sh

brew-dump:
	bash scripts/brew-dump.sh
