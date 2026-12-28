#!/usr/bin/env bash
# Link every skill in this repo into the folders AI tools read.
#   ~/.claude/skills   Claude Code, OpenCode
#   ~/.agents/skills   Pi, OpenCode
# Pass one or more folders to use those instead: ./install.sh ~/some/skills
# Safe to rerun. Anything that is not already a link to this repo is left alone.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -gt 0 ]; then targets=("$@"); else targets=("$HOME/.claude/skills" "$HOME/.agents/skills"); fi

skipped=0
for target in "${targets[@]}"; do
  mkdir -p "$target"
  for skill in "$repo"/skills/*/; do
    skill="${skill%/}"
    link="$target/$(basename "$skill")"
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$skill" ]; then
      continue
    elif [ -e "$link" ] || [ -L "$link" ]; then
      echo "skipped: $link already exists" >&2
      skipped=1
    else
      ln -s "$skill" "$link"
      echo "linked:  $link"
    fi
  done
done
exit "$skipped"
