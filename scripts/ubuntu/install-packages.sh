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
	fzf
	gh
	git
	git-doc
	git-man
	gnupg
	golang-go
	htop
	jq
	libsqlite3-dev
	luarocks
	python3-dev
	python3-pip
	python3-venv
	ripgrep
	screen
	tmux
	unzip
	wget
	xclip
	zsh
)

dotfiles_log "Updating apt metadata"
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get update

dotfiles_log "Installing base ${DOTFILES_OS_ID} packages"
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get install -y \
	-o Dpkg::Options::=--force-confdef \
	-o Dpkg::Options::=--force-confold \
	"${packages[@]}"

dotfiles_log "Package install complete"
