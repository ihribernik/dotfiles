#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_detect_arch
dotfiles_require_command apt-get
dotfiles_require_command git
dotfiles_require_command make

NEOVIM_VERSION="${NEOVIM_VERSION:-v0.13.0}"
[[ "${NEOVIM_VERSION}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]] ||
	dotfiles_error "Invalid NEOVIM_VERSION: ${NEOVIM_VERSION}"

version_no_v="${NEOVIM_VERSION#v}"
if command -v nvim >/dev/null 2>&1; then
	current_line="$(nvim --version 2>/dev/null | head -n 1 || true)"
	if [[ "${current_line}" == *"v${version_no_v}"* ]]; then
		dotfiles_log "Neovim ${NEOVIM_VERSION} is already installed"
		exit 0
	fi
fi

repo_dir="${NEOVIM_REPO_DIR:-${HOME}/dev/personal/neovim}"

dotfiles_log "Installing Neovim build dependencies"
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get update
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get install -y \
	-o Dpkg::Options::=--force-confdef \
	-o Dpkg::Options::=--force-confold \
	ninja-build gettext cmake unzip curl build-essential

dotfiles_log "Building Neovim ${NEOVIM_VERSION} from source"
if [[ ! -d "${repo_dir}/.git" ]]; then
	dotfiles_ensure_dir "$(dirname "${repo_dir}")"
	git clone https://github.com/neovim/neovim.git "${repo_dir}"
fi

git -C "${repo_dir}" fetch --tags --force origin
git -C "${repo_dir}" checkout --force "${NEOVIM_VERSION}"

make -C "${repo_dir}" CMAKE_BUILD_TYPE=Release
dotfiles_root make -C "${repo_dir}" install

dotfiles_log "Neovim install complete"
