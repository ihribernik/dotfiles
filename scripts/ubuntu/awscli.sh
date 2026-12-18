#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=../common/helpers.sh
source "${DOTFILES_DIR}/common/helpers.sh"

dotfiles_detect_os
dotfiles_detect_arch
dotfiles_require_command unzip
dotfiles_require_command gpg

AWS_CLI_VERSION="${AWS_CLI_VERSION:-2.44.4}"
[[ "${AWS_CLI_VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	dotfiles_error "Invalid AWS_CLI_VERSION: ${AWS_CLI_VERSION}"

if command -v aws >/dev/null 2>&1; then
	current_version="$(aws --version 2>/dev/null || true)"
	if [[ "${current_version}" == "aws-cli/${AWS_CLI_VERSION}" || "${current_version}" == "aws-cli/${AWS_CLI_VERSION} "* ]]; then
		dotfiles_log "AWS CLI ${AWS_CLI_VERSION} is already installed"
		exit 0
	fi
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

asset="awscli-exe-linux-${DOTFILES_ARCH_GNU}-${AWS_CLI_VERSION}.zip"
base_url="https://awscli.amazonaws.com/${asset}"

dotfiles_log "Installing AWS CLI ${AWS_CLI_VERSION} (${DOTFILES_ARCH_GNU})"
dotfiles_download "${base_url}" "${tmpdir}/${asset}"
dotfiles_download "${base_url}.sig" "${tmpdir}/${asset}.sig"

cat >"${tmpdir}/aws-cli-public-key.asc" <<'EOF'
-----BEGIN PGP PUBLIC KEY BLOCK-----

mQINBF2Cr7UBEADJZHcgusOJl7ENSyumXh85z0TRV0xJorM2B/JL0kHOyigQluUG
ZMLhENaG0bYatdrKP+3H91lvK050pXwnO/R7fB/FSTouki4ciIx5OuLlnJZIxSzx
PqGl0mkxImLNbGWoi6Lto0LYxqHN2iQtzlwTVmq9733zd3XfcXrZ3+LblHAgEt5G
TfNxEKJ8soPLyWmwDH6HWCnjZ/aIQRBTIQ05uVeEoYxSh6wOai7ss/KveoSNBbYz
gbdzoqI2Y8cgH2nbfgp3DSasaLZEdCSsIsK1u05CinE7k2qZ7KgKAUIcT/cR/grk
C6VwsnDU0OUCideXcQ8WeHutqvgZH1JgKDbznoIzeQHJD238GEu+eKhRHcz8/jeG
94zkcgJOz3KbZGYMiTh277Fvj9zzvZsbMBCedV1BTg3TqgvdX4bdkhf5cH+7NtWO
lrFj6UwAsGukBTAOxC0l/dnSmZhJ7Z1KmEWilro/gOrjtOxqRQutlIqG22TaqoPG
fYVN+en3Zwbt97kcgZDwqbuykNt64oZWc4XKCa3mprEGC3IbJTBFqglXmZ7l9ywG
EEUJYOlb2XrSuPWml39beWdKM8kzr1OjnlOm6+lpTRCBfo0wa9F8YZRhHPAkwKkX
XDeOGpWRj4ohOx0d2GWkyV5xyN14p2tQOCdOODmz80yUTgRpPVQUtOEhXQARAQAB
tCFBV1MgQ0xJIFRlYW0gPGF3cy1jbGlAYW1hem9uLmNvbT6JAlQEEwEIAD4CGwMF
CwkIBwIGFQoJCAsCBBYCAwECHgECF4AWIQT7Xbd/1cEYuAURraimMQrMRnJHXAUC
akV0ygUJDqP4lQAKCRCmMQrMRnJHXFHjD/9eyZLYcKuQOlLvtqSDtUBiEZf6ZZjM
i3ygYH8rJNtuToUH+HvSpe819urJCquXhDrlK6N+aqW0hCLtNABJG/vsafIgvIYJ
hSGgpgtNnQyMV1jViRWqPjbouw8OkYKBThUfT1i2Y+wn58ifs6ODBCmTexWtXspA
Si+Gt49xDOW0APmbOPnI+a4HJW6tVEo6MWS0WjzpiBayR3d1A4pt4YrPfSdDgpLo
h2SLQqlRqvvVZJaWBjhkErNFpfsBA06sDcPEOb0G8LBUbR4WOcdvhe5LubJbZuxC
AG9kNPCVeQP1ixwjgjXKysaxeQ6rv0VzIQgRp6tLVLWhy6AKDNvLjFSsmXZ1Wl08
Y/RlOHXlzLuQMRE6sR1wOdRxc9TsrNWTGiBK65cvSWOy03JeBkQQ8pesqltiyxI9
U21kkgiXtTSKNGfKK8pO27D81YANhRqPK7iTp6kuFiY2WtOg90KTMNlIT+Ff85Y2
b1rHj6Z0SrCkJujhWk3IBPic/wJgz01LEc/OAdUPlby90RJZcIBhSlWhT7mXnXIO
c0HWlNQrns2s3CTyYwZSiSlYe9ApeLwhjDo8NhbFuCAy61l6O5UsR4AfZxx/rGKv
2wFb1/RN/P4gNe6vmxZAPjR0AQcwD3tc2McimOLr/22kmPz8IH3I0X7WoSFr0Biz
E91G7bb0hOb/cA==
=knv7
-----END PGP PUBLIC KEY BLOCK-----
EOF

export GNUPGHOME="${tmpdir}/gnupg"
mkdir -m 700 "${GNUPGHOME}"
gpg --batch --quiet --import "${tmpdir}/aws-cli-public-key.asc"
if ! gpg_status="$(gpg --batch --status-fd=1 --verify \
	"${tmpdir}/${asset}.sig" "${tmpdir}/${asset}" 2>"${tmpdir}/gpg.err")" ||
	[[ "${gpg_status}" != *"[GNUPG:] VALIDSIG FB5DB77FD5C118B80511ADA8A6310ACC4672475C "* ]]; then
	cat "${tmpdir}/gpg.err" >&2
	dotfiles_error "Signature verification failed for ${asset}"
fi

unzip -q "${tmpdir}/${asset}" -d "${tmpdir}"
install_args=()
if [[ -d /usr/local/aws-cli ]]; then
	install_args+=(--update)
fi
dotfiles_root "${tmpdir}/aws/install" --install-dir /usr/local/aws-cli --bin-dir /usr/local/bin "${install_args[@]}"

dotfiles_log "AWS CLI install complete"
