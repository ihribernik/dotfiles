#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_detect_arch
dotfiles_require_command install
dotfiles_require_command tar

UV_VERSION="${UV_VERSION:-0.14.0}"
[[ "${UV_VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid UV_VERSION: ${UV_VERSION}"

if command -v uv >/dev/null 2>&1; then
	current_version="$(uv --version 2>/dev/null || true)"
	if [[ "${current_version}" == "uv ${UV_VERSION}" || "${current_version}" == "uv ${UV_VERSION} "* ]]; then
		dotfiles_log "uv ${UV_VERSION} is already installed"
		exit 0
	fi
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

asset="uv-${DOTFILES_ARCH_GNU}-unknown-linux-gnu.tar.gz"
release_url="https://github.com/astral-sh/uv/releases/download/${UV_VERSION}"

dotfiles_log "Installing uv ${UV_VERSION} (${DOTFILES_ARCH_GNU})"
dotfiles_download "${release_url}/${asset}" "${tmpdir}/${asset}"
dotfiles_download "${release_url}/${asset}.sha256" "${tmpdir}/${asset}.sha256"

expected_checksum="$(awk 'NF {print $1; exit}' "${tmpdir}/${asset}.sha256")"
dotfiles_verify_sha256 "${tmpdir}/${asset}" "${expected_checksum}"

tar -xzf "${tmpdir}/${asset}" -C "${tmpdir}"
dotfiles_root install -m 0755 "${tmpdir}/uv-${DOTFILES_ARCH_GNU}-unknown-linux-gnu/uv" /usr/local/bin/uv
dotfiles_root install -m 0755 "${tmpdir}/uv-${DOTFILES_ARCH_GNU}-unknown-linux-gnu/uvx" /usr/local/bin/uvx

dotfiles_log "uv install complete"
