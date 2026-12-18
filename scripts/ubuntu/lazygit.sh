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

LAZYGIT_VERSION="${LAZYGIT_VERSION:-v0.68.0}"
[[ "${LAZYGIT_VERSION}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]] ||
	dotfiles_error "Invalid LAZYGIT_VERSION: ${LAZYGIT_VERSION}"

version_no_v="${LAZYGIT_VERSION#v}"

if command -v lazygit >/dev/null 2>&1; then
	current_version="$(lazygit --version 2>/dev/null || true)"
	if [[ "${current_version}" == *"version=${version_no_v}"* ]]; then
		dotfiles_log "lazygit ${LAZYGIT_VERSION} is already installed"
		exit 0
	fi
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

asset="lazygit_${version_no_v}_linux_${DOTFILES_ARCH_X86}.tar.gz"
release_url="https://github.com/jesseduffield/lazygit/releases/download/${LAZYGIT_VERSION}"

dotfiles_log "Installing lazygit ${LAZYGIT_VERSION} (${DOTFILES_ARCH_X86})"
dotfiles_download "${release_url}/${asset}" "${tmpdir}/${asset}"
dotfiles_download "${release_url}/checksums.txt" "${tmpdir}/checksums.txt"

expected_checksum="$(awk -v file="${asset}" '$2 == file {print $1; exit}' "${tmpdir}/checksums.txt")"
[[ -n "${expected_checksum}" ]] || dotfiles_error "Checksum not found for ${asset}"
dotfiles_verify_sha256 "${tmpdir}/${asset}" "${expected_checksum}"

tar -xzf "${tmpdir}/${asset}" -C "${tmpdir}" lazygit
dotfiles_root install -m 0755 "${tmpdir}/lazygit" /usr/local/bin/lazygit

dotfiles_log "lazygit install complete"
