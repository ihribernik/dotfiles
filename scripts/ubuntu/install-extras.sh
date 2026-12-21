#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os

dotfiles_log "Installing extra packages from ${SCRIPT_DIR}"

for script in podman kubectl lazygit minikube nvim rustup awscli uv nvm oh-my-zsh pre-commit; do
	dotfiles_log "Running ${script}.sh"
	bash "${SCRIPT_DIR}/${script}.sh"
done

dotfiles_log "Done with extra packages"
