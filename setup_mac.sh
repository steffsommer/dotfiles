#!/usr/bin/env zsh

# Prevent running as root
if [[ $EUID -eq 0 ]]; then
  echo "[ERR] You cannot run this script as root"
  exit 1
fi

dotfiles_dir=$(cd "$(dirname "$0")" && pwd)

typeset -A filesToSymlink

filesToSymlink=(
  nvim                       "$HOME/.config/nvim"
  .bashrc                    "$HOME/.bashrc"
  .tigrc                     "$HOME/.tigrc"
  zellij_config.kdl          "$HOME/.config/zellij/config.kdl"
  ghostty                    "$HOME/.config/ghostty"
  .ideavimrc                 "$HOME/.ideavimrc"
  aerospace                  "$HOME/.config/aerospace"
  .claude/settings.json      "$HOME/.claude/settings.json"
  .claude/keybindings.json   "$HOME/.claude/keybindings.json"
  .claude/scripts            "$HOME/.claude/scripts"
  .claude/CLAUDE.md          "$HOME/.claude/CLAUDE.md"
)

echo "[INFO] Symlinking dotfiles ..."

for file in "${(@k)filesToSymlink}"; do
  target_path="${filesToSymlink[$file]}"
  origin_path="$dotfiles_dir/$file"
  echo "  -> linking $file"
  mkdir -p "$(dirname "$target_path")"
  [[ -e "$target_path" || -L "$target_path" ]] && rm -rf "$target_path"
  ln -s "$origin_path" "$target_path"
done

echo "[INFO] Done."

