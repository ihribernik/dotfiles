#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_require_command apt-get

packages=()

if ! command -v podman >/dev/null 2>&1; then
	packages+=(podman)
fi

if ! command -v podman-compose >/dev/null 2>&1; then
	packages+=(podman-compose)
fi

if [[ "${#packages[@]}" -eq 0 ]]; then
	podman_version="$(podman --version 2>/dev/null || true)"
	compose_version="$(podman-compose --version 2>/dev/null || true)"
	dotfiles_log "podman is already installed${podman_version:+: ${podman_version}}"
	dotfiles_log "podman-compose is already installed${compose_version:+: ${compose_version}}"
	exit 0
fi

dotfiles_log "Installing missing packages: ${packages[*]}"

dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get update
dotfiles_root env DEBIAN_FRONTEND=noninteractive apt-get install -y \
	-o Dpkg::Options::=--force-confdef \
	-o Dpkg::Options::=--force-confold \
	"${packages[@]}"

dotfiles_log "podman install complete"
