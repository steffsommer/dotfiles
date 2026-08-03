#!/usr/bin/env bash

if [[ $EUID -eq 0 ]]; then
  echo "[ERR] You cannot run this script as root"
  exit 1
fi

dotfiles_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

declare -A filesToSymlink
filesToSymlink=(
  ["nvim"]="$HOME/.config/nvim"
  [".bashrc"]="$HOME/.bashrc"
  [".zshrc"]="$HOME/.zshrc"
  [".gitconfig"]="$HOME/.gitconfig"
  ["tmux.conf"]="$HOME/.config/tmux/tmux.conf"
  [".tigrc"]="$HOME/.tigrc"
  ["zellij_config.kdl"]="$HOME/.config/zellij/config.kdl"
  [".claude/settings.json"]="$HOME/.claude/settings.json"
  [".claude/keybindings.json"]="$HOME/.claude/keybindings.json"
  [".claude/scripts"]="$HOME/.claude/scripts"
  [".claude/CLAUDE.md"]="$HOME/.claude/CLAUDE.md"
)

echo "[INFO] Symlinking dotfiles ..."
for file in "${!filesToSymlink[@]}"
do
  echo "  -> linking $file"
  mkdir -p $(dirname ${filesToSymlink[$file]})
  origin_file_path=$dotfiles_dir/$file
  link_target_path=${filesToSymlink[$file]}
  ln -sf $origin_file_path $link_target_path
done

echo "[INFO] Done."
