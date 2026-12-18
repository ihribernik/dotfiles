#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os

NVM_VERSION="${NVM_VERSION:-v0.42.0}"
NODE_VERSION="${NODE_VERSION:-v26.15.1}"
NEOVIM_NODE_VERSION="${NEOVIM_NODE_VERSION:-5.5.0}"
[[ "${NVM_VERSION}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid NVM_VERSION: ${NVM_VERSION}"
[[ "${NODE_VERSION}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid NODE_VERSION: ${NODE_VERSION}"
[[ "${NEOVIM_NODE_VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid NEOVIM_NODE_VERSION: ${NEOVIM_NODE_VERSION}"

dotfiles_require_command git
dotfiles_require_command curl
dotfiles_require_command tar

NVM_DIR="${NVM_DIR:-${HOME}/.nvm}"
export NVM_DIR

node_bin="${NVM_DIR}/versions/node/${NODE_VERSION}/bin/node"
neovim_node_pkg="${NVM_DIR}/versions/node/${NODE_VERSION}/lib/node_modules/neovim/package.json"

if [[ -s "${NVM_DIR}/nvm.sh" && -x "${node_bin}" ]] &&
	grep -q "\"version\": \"${NEOVIM_NODE_VERSION}\"" "${neovim_node_pkg}" 2>/dev/null; then
	current_nvm="$(git -C "${NVM_DIR}" describe --tags --exact-match 2>/dev/null || true)"
	if [[ "${current_nvm}" == "${NVM_VERSION}" ]]; then
		dotfiles_log "nvm ${NVM_VERSION}, Node ${NODE_VERSION}, and neovim npm package ${NEOVIM_NODE_VERSION} are already installed"
		exit 0
	fi
fi

if [[ ! -d "${NVM_DIR}/.git" ]]; then
	if [[ -e "${NVM_DIR}" && -n "$(ls -A "${NVM_DIR}" 2>/dev/null)" ]]; then
		dotfiles_error "${NVM_DIR} exists but is not an nvm git checkout"
	fi
	dotfiles_log "Installing nvm ${NVM_VERSION}"
	git clone --depth 1 --branch "${NVM_VERSION}" https://github.com/nvm-sh/nvm.git "${NVM_DIR}"
else
	current_nvm="$(git -C "${NVM_DIR}" describe --tags --exact-match 2>/dev/null || true)"
	if [[ "${current_nvm}" != "${NVM_VERSION}" ]]; then
		dotfiles_log "Updating nvm to ${NVM_VERSION}"
		git -C "${NVM_DIR}" fetch --force --tags origin
		git -C "${NVM_DIR}" checkout --force "${NVM_VERSION}"
	fi
fi

(
	set +Eeuo pipefail
	trap - ERR

	# shellcheck source=/dev/null
	source "${NVM_DIR}/nvm.sh"

	if [[ ! -x "${node_bin}" ]]; then
		dotfiles_log "Installing Node ${NODE_VERSION}"
		nvm install "${NODE_VERSION}"
	fi
	nvm alias default "${NODE_VERSION}" >/dev/null

	if ! grep -q "\"version\": \"${NEOVIM_NODE_VERSION}\"" "${neovim_node_pkg}" 2>/dev/null; then
		dotfiles_log "Installing neovim npm package ${NEOVIM_NODE_VERSION}"
		npm install -g "neovim@${NEOVIM_NODE_VERSION}"
	fi
)

dotfiles_log "nvm/Node install complete"
