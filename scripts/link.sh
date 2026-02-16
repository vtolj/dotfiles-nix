#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TIMESTAMP="$(date +%Y%m%d%H%M%S)"

link_file() {
  local source_path="$1"
  local target_path="$2"

  if [[ -L "$target_path" ]]; then
    local current_target
    current_target="$(readlink "$target_path")"
    if [[ "$current_target" == "$source_path" ]]; then
      echo "ok: $target_path -> $source_path"
      return 0
    fi
  fi

  if [[ -e "$target_path" || -L "$target_path" ]]; then
    local backup_path="${target_path}.bak.${TIMESTAMP}"
    mv "$target_path" "$backup_path"
    echo "backup: $target_path -> $backup_path"
  fi

  ln -s "$source_path" "$target_path"
  echo "link: $target_path -> $source_path"
}

ensure_local_file() {
  local target_path="$1"
  local example_path="$2"
  local description="$3"

  if [[ -f "$target_path" ]]; then
    return
  fi

  if [[ -n "$example_path" && -f "$example_path" ]]; then
    cp "$example_path" "$target_path"
    echo "create: $target_path (from $(basename "$example_path"))"
    return
  fi

  {
    echo "$description"
    echo "# This file is intentionally not tracked by git."
  } > "$target_path"
  echo "create: $target_path"
}

mkdir -p "$HOME/.vim" "$HOME/.vim/undo"

link_file "$REPO_ROOT/zsh/.zprofile" "$HOME/.zprofile"
link_file "$REPO_ROOT/zsh/.zshrc" "$HOME/.zshrc"
link_file "$REPO_ROOT/tmux/.tmux.conf" "$HOME/.tmux.conf"
link_file "$REPO_ROOT/vim/.vimrc" "$HOME/.vimrc"

ensure_local_file "$HOME/.zshrc.local" "$REPO_ROOT/zsh/.zshrc.local.example" \
  "# ~/.zshrc.local: machine-local aliases, paths, and secrets"
ensure_local_file "$HOME/.tmux.conf.local" "$REPO_ROOT/tmux/.tmux.conf.local.example" \
  "# ~/.tmux.conf.local: machine-local tmux settings"
ensure_local_file "$HOME/.vimrc.local" "$REPO_ROOT/vim/.vimrc.local.example" \
  '" ~/.vimrc.local: machine-local vim settings'

echo "done: dotfiles linked"
