#!/usr/bin/env bash
set -euo pipefail

WITH_OMZ=0
REPO_URL="${DOTFILES_REPO_URL:-https://github.com/vtolj/dotfiles-nix}"
TARGET_DIR="${DOTFILES_DIR:-$HOME/.dotfiles-nix}"

usage() {
  cat <<'USAGE'
Usage: scripts/remote-install.sh [--with-omz]

Environment overrides:
  DOTFILES_REPO_URL  Git URL to clone (default: https://github.com/vtolj/dotfiles-nix)
  DOTFILES_DIR       Clone destination (default: $HOME/.dotfiles-nix)
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --with-omz)
      WITH_OMZ=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

command -v git >/dev/null 2>&1 || {
  echo "error: git is required to clone dotfiles repository" >&2
  exit 1
}

if [[ -d "$TARGET_DIR/.git" ]]; then
  echo "ok: using existing repo at $TARGET_DIR"
  git -C "$TARGET_DIR" pull --ff-only
elif [[ -e "$TARGET_DIR" ]]; then
  echo "error: target path exists and is not a git repo: $TARGET_DIR" >&2
  exit 1
else
  echo "install: cloning $REPO_URL -> $TARGET_DIR"
  git clone --depth 1 "$REPO_URL" "$TARGET_DIR"
fi

cd "$TARGET_DIR"
if [[ $WITH_OMZ -eq 1 ]]; then
  ./scripts/bootstrap.sh --with-omz
else
  ./scripts/bootstrap.sh
fi
