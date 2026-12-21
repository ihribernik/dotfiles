#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_require_command git

OH_MY_ZSH_DIR="${OH_MY_ZSH_DIR:-${HOME}/.oh-my-zsh}"
OH_MY_ZSH_COMMIT="${OH_MY_ZSH_COMMIT:-3655f0065ddc5d5c53211581de215a3d7f95ed5b}"
[[ "${OH_MY_ZSH_COMMIT}" =~ ^[0-9a-f]{40}$ ]] ||
	dotfiles_error "Invalid OH_MY_ZSH_COMMIT: ${OH_MY_ZSH_COMMIT}"

if [[ -d "${OH_MY_ZSH_DIR}/.git" ]]; then
	current_commit="$(git -C "${OH_MY_ZSH_DIR}" rev-parse HEAD 2>/dev/null || true)"
	if [[ "${current_commit}" == "${OH_MY_ZSH_COMMIT}" ]]; then
		dotfiles_log "oh-my-zsh ${OH_MY_ZSH_COMMIT} is already installed"
		exit 0
	fi

	dotfiles_log "Updating oh-my-zsh to ${OH_MY_ZSH_COMMIT}"
	git -C "${OH_MY_ZSH_DIR}" fetch --depth 1 origin "${OH_MY_ZSH_COMMIT}"
	git -C "${OH_MY_ZSH_DIR}" checkout --force FETCH_HEAD
else
	if [[ -e "${OH_MY_ZSH_DIR}" && -n "$(ls -A "${OH_MY_ZSH_DIR}" 2>/dev/null)" ]]; then
		dotfiles_error "${OH_MY_ZSH_DIR} exists but is not an oh-my-zsh git checkout"
	fi

	dotfiles_log "Installing oh-my-zsh ${OH_MY_ZSH_COMMIT}"
	git clone --filter=blob:none --no-checkout https://github.com/ohmyzsh/ohmyzsh.git "${OH_MY_ZSH_DIR}"
	git -C "${OH_MY_ZSH_DIR}" fetch --depth 1 origin "${OH_MY_ZSH_COMMIT}"
	git -C "${OH_MY_ZSH_DIR}" checkout --force FETCH_HEAD
fi

dotfiles_log "oh-my-zsh install complete"
