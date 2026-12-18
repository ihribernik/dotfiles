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

KUBECTL_VERSION="${KUBECTL_VERSION:-v1.38.0}"
[[ "${KUBECTL_VERSION}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]] ||
	dotfiles_error "Invalid KUBECTL_VERSION: ${KUBECTL_VERSION}"

if command -v kubectl >/dev/null 2>&1; then
	current_version="$(kubectl version --client 2>/dev/null || true)"
	if [[ "${current_version}" == *"${KUBECTL_VERSION}"* ]]; then
		dotfiles_log "kubectl ${KUBECTL_VERSION} is already installed"
		exit 0
	fi
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

base_url="https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${DOTFILES_ARCH_GO}"

dotfiles_log "Installing kubectl ${KUBECTL_VERSION} (${DOTFILES_ARCH_GO})"
dotfiles_download "${base_url}/kubectl" "${tmpdir}/kubectl"
dotfiles_download "${base_url}/kubectl.sha256" "${tmpdir}/kubectl.sha256"

expected_checksum="$(awk 'NF {print $1; exit}' "${tmpdir}/kubectl.sha256")"
dotfiles_verify_sha256 "${tmpdir}/kubectl" "${expected_checksum}"

dotfiles_root install -m 0755 "${tmpdir}/kubectl" /usr/local/bin/kubectl

dotfiles_log "kubectl install complete"
