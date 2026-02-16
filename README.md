# dotfiles-nix (Debian/Ubuntu)

Minimal, open-source Debian/Ubuntu dotfiles with safe defaults and local overrides.

## Quick Start

```bash
git clone https://github.com/vtolj/dotfiles-nix dotfiles-nix
cd dotfiles-nix
./scripts/bootstrap.sh
```

## Remote Install (curl or wget)

Inspect first:

```bash
curl -fsSL https://raw.githubusercontent.com/vtolj/dotfiles-nix/main/scripts/remote-install.sh
```

Run:

```bash
curl -fsSL https://raw.githubusercontent.com/vtolj/dotfiles-nix/main/scripts/remote-install.sh | bash -s -- --with-omz
```

Or with `wget`:

```bash
wget -qO- https://raw.githubusercontent.com/vtolj/dotfiles-nix/main/scripts/remote-install.sh | bash -s -- --with-omz
```

Optional environment overrides:

- `DOTFILES_DIR` (default: `$HOME/.dotfiles-nix`)
- `DOTFILES_REPO_URL` (default: `https://github.com/vtolj/dotfiles-nix`)

## What It Does

- Installs base packages via apt (zsh, tmux, vim, git, curl, wget, fzf, ripgrep)
- Symlinks tracked configs into `~`
- Creates local override files if missing

## Local Overrides (No Secrets in Git)

These files are untracked and are the correct place for secrets, hostnames, and private paths:

- `~/.zshrc.local`
- `~/.tmux.conf.local`
- `~/.vimrc.local`

Example templates are in:

- `zsh/.zshrc.local.example`
- `tmux/.tmux.conf.local.example`
- `vim/.vimrc.local.example`

## Optional: Oh My Zsh

```bash
./scripts/bootstrap.sh --with-omz
```

## Optional: Secret Scan

```bash
./scripts/scan-secrets.sh
```

## Notes

- Debian/Ubuntu only (uses `apt-get`).
- Tracked files are intentionally generic and safe to publish.
