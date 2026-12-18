#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_detect_arch

RUSTUP_VERSION="${RUSTUP_VERSION:-1.29.4}"
RUST_TOOLCHAIN="${RUST_TOOLCHAIN:-1.100.1}"
RUST_COMPONENTS=(rust-analyzer rustfmt clippy)
[[ "${RUSTUP_VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid RUSTUP_VERSION: ${RUSTUP_VERSION}"

rust_components_installed() {
	local installed component
	installed="$(rustup component list --toolchain "${RUST_TOOLCHAIN}" --installed 2>/dev/null || true)"
	for component in "${RUST_COMPONENTS[@]}"; do
		[[ "${installed}" == *"${component}"* ]] || return 1
	done
}

if ! command -v rustup >/dev/null 2>&1 && [[ -x "${HOME}/.cargo/bin/rustup" ]]; then
	export PATH="${HOME}/.cargo/bin:${PATH}"
fi

if command -v rustup >/dev/null 2>&1; then
	toolchains="$(rustup toolchain list 2>/dev/null || true)"
	if [[ "${toolchains}" == *"${RUST_TOOLCHAIN}"* ]]; then
		if rust_components_installed; then
			dotfiles_log "rustup and Rust ${RUST_TOOLCHAIN} are already installed"
			exit 0
		fi

		dotfiles_log "Installing missing Rust components for ${RUST_TOOLCHAIN}"
		rustup component add "${RUST_COMPONENTS[@]}" --toolchain "${RUST_TOOLCHAIN}"
		dotfiles_log "Rust ${RUST_TOOLCHAIN} components install complete"
		exit 0
	fi

	dotfiles_log "rustup is installed; installing Rust ${RUST_TOOLCHAIN}"
	rustup toolchain install "${RUST_TOOLCHAIN}" --profile minimal
	rustup default "${RUST_TOOLCHAIN}"
	rustup component add "${RUST_COMPONENTS[@]}" --toolchain "${RUST_TOOLCHAIN}"
	dotfiles_log "Rust ${RUST_TOOLCHAIN} install complete"
	exit 0
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

base_url="https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/${DOTFILES_ARCH_RUSTUP}"

dotfiles_log "Installing rustup ${RUSTUP_VERSION} (${DOTFILES_ARCH_RUSTUP})"
dotfiles_download "${base_url}/rustup-init" "${tmpdir}/rustup-init"
dotfiles_download "${base_url}/rustup-init.sha256" "${tmpdir}/rustup-init.sha256"

expected_checksum="$(awk 'NF {print $1; exit}' "${tmpdir}/rustup-init.sha256")"
dotfiles_verify_sha256 "${tmpdir}/rustup-init" "${expected_checksum}"

chmod +x "${tmpdir}/rustup-init"
"${tmpdir}/rustup-init" -y --no-modify-path --profile minimal --default-toolchain "${RUST_TOOLCHAIN}"
export PATH="${HOME}/.cargo/bin:${PATH}"
rustup component add "${RUST_COMPONENTS[@]}" --toolchain "${RUST_TOOLCHAIN}"

dotfiles_log "rustup install complete"
