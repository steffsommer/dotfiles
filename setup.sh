#!/usr/bin/env bash

################################################################################
# files to symlink for both Linux and Mac environments
################################################################################
declare -A filesToSymlink
filesToSymlink=(
  ["nvim"]="$HOME/.config/nvim"
  [".bashrc"]="$HOME/.bashrc"
  ["tmux.conf"]="$HOME/.config/tmux/tmux.conf"
  [".tigrc"]="$HOME/.tigrc"
  ["zellij_config.kdl"]="$HOME/.config/zellij/config.kdl"
  # [".claude/settings.json"]="$HOME/.claude/settings.json" # ignored, because it has some machine-specific values
  [".claude/keybindings.json"]="$HOME/.claude/keybindings.json"
  [".claude/scripts"]="$HOME/.claude/scripts"
  [".claude/CLAUDE.md"]="$HOME/.claude/CLAUDE.md"
  [".claude/skills"]="$HOME/.claude/skills"
)

################################################################################
# files to symlink for on MacOS only
################################################################################
if [[ "$OSTYPE" == darwin* ]]; then
  filesToSymlink["ghostty"]="$HOME/.config/ghostty"
  filesToSymlink[".ideavimrc"]="$HOME/.ideavimrc"
  filesToSymlink["aerospace"]="$HOME/.config/aerospace"
fi

if [[ $EUID -eq 0 ]]; then
  echo "[ERR] You cannot run this script as root"
  exit 1
fi

dotfiles_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

echo "[INFO] Symlinking dotfiles ..."
for file in "${!filesToSymlink[@]}"
do
  echo "  -> linking $file"
  target_path="${filesToSymlink[$file]}"
  origin_path="$dotfiles_dir/$file"
  mkdir -p "$(dirname "$target_path")"
  [[ -e "$target_path" || -L "$target_path" ]] && rm -rf "$target_path"
  ln -s "$origin_path" "$target_path"
done

echo "[INFO] Done."
