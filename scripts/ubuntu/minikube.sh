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

MINIKUBE_VERSION="${MINIKUBE_VERSION:-v1.39.0}"
[[ "${MINIKUBE_VERSION}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]] ||
	dotfiles_error "Invalid MINIKUBE_VERSION: ${MINIKUBE_VERSION}"

if command -v minikube >/dev/null 2>&1; then
	current_version="$(minikube version 2>/dev/null || true)"
	if [[ "${current_version}" == *"${MINIKUBE_VERSION}"* ]]; then
		dotfiles_log "minikube ${MINIKUBE_VERSION} is already installed"
		exit 0
	fi
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

asset="minikube-linux-${DOTFILES_ARCH_GO}"
base_url="https://storage.googleapis.com/minikube/releases/${MINIKUBE_VERSION}/${asset}"

dotfiles_log "Installing minikube ${MINIKUBE_VERSION} (${DOTFILES_ARCH_GO})"
dotfiles_download "${base_url}" "${tmpdir}/${asset}"
dotfiles_download "${base_url}.sha256" "${tmpdir}/${asset}.sha256"

expected_checksum="$(awk 'NF {print $1; exit}' "${tmpdir}/${asset}.sha256")"
dotfiles_verify_sha256 "${tmpdir}/${asset}" "${expected_checksum}"

dotfiles_root install -m 0755 "${tmpdir}/${asset}" /usr/local/bin/minikube

dotfiles_log "minikube install complete"
