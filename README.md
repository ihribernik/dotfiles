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
- `NEOVIM_VERSION`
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
- `rustup` with the configured Rust toolchain
- AWS CLI v2
- `uv`

The base package installation also includes `gh` (GitHub CLI).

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
