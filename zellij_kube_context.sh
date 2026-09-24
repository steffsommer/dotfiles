#!/usr/bin/env bash
# Print a short alias for the current kubernetes context, for the zjstatus bar
#
# Cluster-specific aliases stay out of the committed zellij config: generic
# dev/staging/production detection lives here, plus an optional machine-local
# override file at ~/.config/zellij/kube-aliases (not committed) with lines:
#   <context-substring> <alias>
# First matching line wins; lines starting with # are ignored

set -euo pipefail

ctx="$(kubectl config current-context 2>/dev/null || true)"
[ -z "$ctx" ] && exit 0

aliases_file="$HOME/.config/zellij/kube-aliases"
if [ -f "$aliases_file" ]; then
  while read -r pattern alias; do
    [ -z "$pattern" ] && continue
    [ "${pattern:0:1}" = "#" ] && continue
    case "$ctx" in
      *"$pattern"*)
        echo "$alias"
        exit 0
        ;;
    esac
  done < "$aliases_file"
fi

# generic fallbacks, longer raw context for anything else
case "$ctx" in
  *prod*) echo "production" ;;
  *stag*) echo "staging" ;;
  *dev*)  echo "dev" ;;
  *)      echo "$ctx" ;;
esac
