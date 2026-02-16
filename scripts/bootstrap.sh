#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL_OMZ=0
OMZ_INSTALL_URL="https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh"
APT_BIN=()

log_install() { printf 'install: %s\n' "$*"; }
log_ok() { printf 'ok: %s\n' "$*"; }
log_skip() { printf 'skip: %s\n' "$*"; }
log_warn() { printf 'warn: %s\n' "$*" >&2; }

usage() {
  cat <<'USAGE'
Usage: ./scripts/bootstrap.sh [--with-omz]

Options:
  --with-omz   Install Oh My Zsh if missing
USAGE
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --with-omz)
        INSTALL_OMZ=1
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        log_warn "unknown argument: $1"
        usage
        exit 1
        ;;
    esac
  done
}

detect_platform() {
  if [[ "$(uname -s)" != "Linux" ]]; then
    log_warn "unsupported OS: $(uname -s)"
    exit 1
  fi
  if [[ ! -r /etc/os-release ]]; then
    log_warn "cannot detect Linux distro (/etc/os-release missing)"
    exit 1
  fi
  # shellcheck disable=SC1091
  . /etc/os-release
  if [[ "${ID:-}" != "debian" && "${ID:-}" != "ubuntu" && "${ID_LIKE:-}" != *debian* ]]; then
    log_warn "unsupported Linux distro: ${ID:-unknown} (Debian/Ubuntu only)"
    exit 1
  fi
  log_ok "platform detected: debian/ubuntu"
}

configure_apt() {
  if [[ $EUID -eq 0 ]]; then
    APT_BIN=(apt-get)
  elif command -v sudo >/dev/null 2>&1; then
    APT_BIN=(sudo -H apt-get)
  else
    log_warn "apt installation requires root or sudo"
    exit 1
  fi
}

apt_install() {
  local packages=("$@")
  log_install "apt package index update"
  DEBIAN_FRONTEND=noninteractive "${APT_BIN[@]}" update -y
  log_install "apt packages: ${packages[*]}"
  DEBIAN_FRONTEND=noninteractive "${APT_BIN[@]}" install -y --no-install-recommends "${packages[@]}"
  log_ok "apt packages installed"
}

install_oh_my_zsh() {
  if [[ $INSTALL_OMZ -ne 1 ]]; then
    log_skip "oh-my-zsh install disabled"
    return
  fi
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    log_skip "oh-my-zsh already installed"
    return
  fi

  local installer
  installer="$(mktemp)"
  if command -v curl >/dev/null 2>&1; then
    log_install "download oh-my-zsh installer"
    curl -fsSL "$OMZ_INSTALL_URL" -o "$installer"
  elif command -v wget >/dev/null 2>&1; then
    log_install "download oh-my-zsh installer (wget)"
    wget -qO "$installer" "$OMZ_INSTALL_URL"
  else
    rm -f "$installer"
    log_warn "curl or wget is required to install oh-my-zsh"
    exit 1
  fi

  log_install "oh-my-zsh unattended install"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh "$installer" --unattended --keep-zshrc
  rm -f "$installer"

  [[ -d "$HOME/.oh-my-zsh" ]] || { log_warn "oh-my-zsh installation did not complete"; exit 1; }
  log_ok "oh-my-zsh installed"
}

link_dotfiles() {
  log_install "link dotfiles into $HOME"
  "$REPO_ROOT/scripts/link.sh"
  log_ok "dotfiles linked"
}

main() {
  parse_args "$@"
  detect_platform
  configure_apt

  apt_install \
    zsh tmux vim git curl wget fzf ripgrep build-essential

  install_oh_my_zsh
  link_dotfiles

  log_ok "bootstrap complete"
}

main "$@"
