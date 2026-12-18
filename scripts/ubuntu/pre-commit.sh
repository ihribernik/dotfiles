#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_require_command uv

PRE_COMMIT_VERSION="${PRE_COMMIT_VERSION:-4.7.0}"
[[ "${PRE_COMMIT_VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid PRE_COMMIT_VERSION: ${PRE_COMMIT_VERSION}"

if command -v pre-commit >/dev/null 2>&1; then
	current_version="$(pre-commit --version 2>/dev/null || true)"
	if [[ "${current_version}" == "pre-commit ${PRE_COMMIT_VERSION}" || "${current_version}" == "pre-commit ${PRE_COMMIT_VERSION} "* ]]; then
		dotfiles_log "pre-commit ${PRE_COMMIT_VERSION} is already installed"
		exit 0
	fi
fi

dotfiles_log "Installing pre-commit ${PRE_COMMIT_VERSION} with uv"
uv tool install --force "pre-commit==${PRE_COMMIT_VERSION}"

dotfiles_log "pre-commit install complete"
