#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_require_command apt-get

packages=(
	ack
	apt-transport-https
	bash-completion
	bat
	build-essential
	ca-certificates
	clang
	curl
	fd-find
	fish
	fontconfig
	fzf
	gh
	git
	git-doc
	git-man
	gnupg
	golang-go
	htop
	jq
	libnotify-bin
	luarocks
	python3-dev
	python3-pip
	python3-venv
	ripgrep
	screen
	tmux
	unzip
	vim
	wget
	xclip
)

dotfiles_log "Updating apt metadata"
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get update

dotfiles_log "Installing base ${DOTFILES_OS_ID} packages"
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get install -y \
	-o Dpkg::Options::=--force-confdef \
	-o Dpkg::Options::=--force-confold \
	"${packages[@]}"

if command -v fc-cache >/dev/null 2>&1; then
	dotfiles_log "Refreshing font cache"
	fc-cache -f >/dev/null
fi

dotfiles_log "Package install complete"
