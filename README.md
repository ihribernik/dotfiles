Dotfiles
========

Cross-platform dotfiles for Debian/Ubuntu and Windows with native install scripts.

Principles
----------

- Package scripts install software; dotfile installers manage configs.
- `install.sh` runs the full Debian/Ubuntu flow: base packages, extras, and dotfiles.
- Existing files are backed up before replacement.
- Reapplying the installer is safe.

Repository layout
-----------------

- `install.sh`
- `install.ps1`
- `scripts/common/`
- `scripts/ubuntu/install-packages.sh`
- `scripts/ubuntu/install-extras.sh`
- `scripts/windows/install-packages.ps1`
- `dotfiles/`
- `local/examples/`

Supported platforms
-------------------

- Debian and Ubuntu (including derivatives that declare `debian`/`ubuntu` in `ID_LIKE`).
- Linux `x86_64` and `aarch64`.
- Run the installers as a regular user; `sudo` is used only for system-level changes.

Tool versions
-------------

External tools use pinned versions by default and can be overridden with environment variables:

- `AWS_CLI_VERSION`
- `KUBECTL_VERSION`
- `LAZYGIT_VERSION`
- `MINIKUBE_VERSION`
- `NEOVIM_NODE_VERSION`
- `NEOVIM_VERSION`
- `NODE_VERSION`
- `NVM_VERSION`
- `OH_MY_ZSH_COMMIT`
- `PRE_COMMIT_VERSION`
- `RUSTUP_VERSION`
- `RUST_TOOLCHAIN`
- `UV_VERSION`

Debian/Ubuntu extras
--------------------

`scripts/ubuntu/install-extras.sh` installs or ensures:

- Podman and `podman-compose`
- `kubectl`
- `lazygit`
- `minikube`
- Neovim
- `rustup` with the configured Rust toolchain plus `rust-analyzer`, `rustfmt`, and `clippy`
- AWS CLI v2
- `uv`
- NVM and Node.js
- Oh My Zsh
- `pre-commit` via `uv tool`

The base package installation also includes `gh` (GitHub CLI) and is tuned for headless Debian/Ubuntu systems.

Each extra checks whether it is already installed and skips work when possible.

Install
-------

Debian/Ubuntu full flow:

```bash
git clone <repo>
cd dotfiles
./install.sh
```

Windows packages:

```powershell
git clone <repo>
cd dotfiles
.\scripts\windows\install-packages.ps1
```

Windows dotfiles:

```powershell
.\install.ps1
```

Advanced:

- Debian/Ubuntu base packages only: `./scripts/ubuntu/install-packages.sh`
- Debian/Ubuntu extras only: `./scripts/ubuntu/install-extras.sh`
- Windows packages only: `.\scripts\windows\install-packages.ps1`
- Windows dotfiles only: `.\install.ps1`

WSL
---

When Ubuntu runs under WSL:

- Enable systemd before using Podman/minikube. In `/etc/wsl.conf`:

  ```ini
  [boot]
  systemd=true
  ```

  Then run `wsl --shutdown` from Windows and reopen the distro.
- `xclip` is installed for Neovim's `clipboard=unnamedplus` through WSLg.
- WSL defaults to UTC and does not follow the Windows timezone. To match it (for example, Argentina):

  ```bash
  sudo timedatectl set-timezone America/Argentina/Buenos_Aires
  ```
- Windows Terminal uses `JetBrainsMonoNL Nerd Font`; install that font on Windows for the LazyVim icons.
- `gh auth login` and `aws configure` still need to be run manually after installation.

Shell
-----

`install.sh` installs zsh and links `dotfiles/.zshrc` to `~/.zshrc`. The old bash configuration is kept in the repository for reference but is no longer installed.

To make zsh your login shell:

```bash
chsh -s "$(command -v zsh)"
```

Backups
-------

When a managed target already exists and is not the expected link, it is moved to:

```text
~/.dotfiles-backups/<timestamp>/
```

PowerShell uses the matching location under the user profile home directory.

License
-------

See `LICENSE.md`.
