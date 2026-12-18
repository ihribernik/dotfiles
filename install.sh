#!/usr/bin/env bash

set -Eeuo pipefail

trap 'status=$?; printf "[dotfiles] ERROR line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

BASEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=scripts/common/helpers.sh
source "${BASEDIR}/scripts/common/helpers.sh"

if [[ "${EUID:-$(id -u)}" -eq 0 && -z "${DOTFILES_ALLOW_ROOT:-}" ]]; then
	dotfiles_error "Do not run install.sh as root. Run it as your regular user; sudo will be used only where needed."
fi

dotfiles_detect_os
dotfiles_detect_arch

dotfiles_log "Installing core dotfiles from ${BASEDIR}"

core_dirs=(
	"$HOME/dev/personal"
	"$HOME/dev/work"
	"$HOME/.config"
	"$HOME/.local/bin"
)

dotfiles_log "generating parent folders"

for dir in "${core_dirs[@]}"; do
	dotfiles_ensure_dir "$dir"
done

dotfiles_install_link "${BASEDIR}/dotfiles/git/.gitconfig" "$HOME/.gitconfig"
dotfiles_install_link "${BASEDIR}/dotfiles/git/.gitconfig_work" "$HOME/.gitconfig_work"
dotfiles_install_link "${BASEDIR}/dotfiles/.editorconfig" "$HOME/.editorconfig"
dotfiles_install_link "${BASEDIR}/dotfiles/tmux/.tmux.conf" "$HOME/.tmux.conf"
dotfiles_install_link "${BASEDIR}/dotfiles/bash/.bash_aliases" "$HOME/.bash_aliases"
dotfiles_install_link "${BASEDIR}/dotfiles/bash/.bash_personal" "$HOME/.bash_personal"
dotfiles_install_link "${BASEDIR}/dotfiles/bash/.bashrc" "$HOME/.bashrc"
dotfiles_install_link "${BASEDIR}/dotfiles/nvim" "$HOME/.config/nvim"

bash "${BASEDIR}/scripts/ubuntu/install-packages.sh"
bash "${BASEDIR}/scripts/ubuntu/install-extras.sh"

dotfiles_log "Install complete"
