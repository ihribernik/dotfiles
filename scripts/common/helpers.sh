#!/usr/bin/env bash

set -euo pipefail

DOTFILES_BACKUP_ROOT="${DOTFILES_BACKUP_ROOT:-$HOME/.dotfiles-backups}"
DOTFILES_RUN_TIMESTAMP="${DOTFILES_RUN_TIMESTAMP:-$(date -u +"%Y%m%dT%H%M%SZ")}"

dotfiles_log() {
	printf '[dotfiles] %s\n' "$*"
}

dotfiles_error() {
	printf '[dotfiles] ERROR: %s\n' "$*" >&2
	exit 1
}

dotfiles_require_command() {
	command -v "$1" >/dev/null 2>&1 || dotfiles_error "Required command not found: $1"
}

dotfiles_root() {
	if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
		"$@"
	else
		dotfiles_require_command sudo
		sudo "$@"
	fi
}

dotfiles_detect_os() {
	local os_release="${DOTFILES_OS_RELEASE:-/etc/os-release}"
	local ID="" ID_LIKE="" NAME="" PRETTY_NAME="" VERSION_CODENAME="" UBUNTU_CODENAME=""

	[[ -r "${os_release}" ]] || dotfiles_error "Cannot read ${os_release}"

	# shellcheck disable=SC1090
	source "${os_release}"

	DOTFILES_OS_ID="${ID:-}"
	DOTFILES_OS_LIKE="${ID_LIKE:-}"
	DOTFILES_OS_NAME="${PRETTY_NAME:-${NAME:-unknown}}"

	case " ${DOTFILES_OS_ID} ${DOTFILES_OS_LIKE} " in
	*" ubuntu "*)
		DOTFILES_APT_REPO_ID="ubuntu"
		DOTFILES_OS_CODENAME="${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}"
		;;
	*" debian "*)
		DOTFILES_APT_REPO_ID="debian"
		DOTFILES_OS_CODENAME="${VERSION_CODENAME:-}"
		;;
	*)
		dotfiles_error "Unsupported OS: ${DOTFILES_OS_NAME}. Debian or Ubuntu is required."
		;;
	esac

	[[ -n "${DOTFILES_OS_CODENAME}" ]] || dotfiles_error "Cannot determine OS codename from ${os_release}"
}

dotfiles_detect_arch() {
	DOTFILES_ARCH_RAW="$(uname -m)"

	case "${DOTFILES_ARCH_RAW}" in
	x86_64 | amd64)
		DOTFILES_ARCH_GO="amd64"
		DOTFILES_ARCH_X86="x86_64"
		DOTFILES_ARCH_GNU="x86_64"
		DOTFILES_ARCH_RUSTUP="x86_64-unknown-linux-gnu"
		;;
	aarch64 | arm64)
		DOTFILES_ARCH_GO="arm64"
		DOTFILES_ARCH_X86="arm64"
		DOTFILES_ARCH_GNU="aarch64"
		DOTFILES_ARCH_RUSTUP="aarch64-unknown-linux-gnu"
		;;
	*)
		dotfiles_error "Unsupported architecture: ${DOTFILES_ARCH_RAW}. Supported: x86_64, aarch64."
		;;
	esac
}

dotfiles_download() {
	local url="$1"
	local destination="$2"

	dotfiles_require_command curl
	curl -fsSL --retry 3 --retry-delay 2 --connect-timeout 15 -o "${destination}" "${url}" ||
		dotfiles_error "Failed to download ${url}"
}

dotfiles_verify_sha256() {
	local file="$1"
	local expected="$2"
	local actual

	expected="$(printf '%s' "${expected}" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')"
	[[ -n "${expected}" ]] || dotfiles_error "Empty checksum for ${file}"

	dotfiles_require_command sha256sum
	actual="$(sha256sum "${file}" | awk '{print $1}')"

	[[ "${actual}" == "${expected}" ]] ||
		dotfiles_error "Checksum mismatch for ${file}: expected ${expected}, got ${actual}"
}

dotfiles_ensure_dir() {
	mkdir -p "$1"
}

dotfiles_backup_dir() {
	local backup_dir="${DOTFILES_BACKUP_ROOT}/${DOTFILES_RUN_TIMESTAMP}"
	mkdir -p "${backup_dir}"
	printf '%s\n' "${backup_dir}"
}

dotfiles_backup_target() {
	local target="$1"
	local backup_dir backup_target

	[[ -e "${target}" || -L "${target}" ]] || return 0

	backup_dir="$(dotfiles_backup_dir)"
	backup_target="${backup_dir}${target}"

	mkdir -p "$(dirname "${backup_target}")"
	mv "${target}" "${backup_target}"
	dotfiles_log "Backed up ${target} to ${backup_target}"
}

dotfiles_same_link() {
	local source="$1"
	local target="$2"

	if [[ -L "${target}" ]]; then
		local current_target
		current_target="$(readlink "${target}")"
		[[ "${current_target}" == "${source}" ]]
		return
	fi

	return 1
}

dotfiles_install_link() {
	local source="$1"
	local target="$2"

	[[ -e "${source}" || -L "${source}" ]] || dotfiles_error "Source does not exist: ${source}"

	dotfiles_ensure_dir "$(dirname "${target}")"

	if dotfiles_same_link "${source}" "${target}"; then
		dotfiles_log "Already linked: ${target}"
		return 0
	fi

	if [[ -e "${target}" || -L "${target}" ]]; then
		dotfiles_backup_target "${target}"
	fi

	ln -s "${source}" "${target}"
	dotfiles_log "Linked ${target} -> ${source}"
}
