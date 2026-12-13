#!/usr/bin/env bash
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${1:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills/task-understanding}"

if [[ ! -f "$src/SKILL.md" ]]; then
  echo "error: SKILL.md not found in $src" >&2
  exit 1
fi

if [[ ! -f "$src/question-bank.md" ]]; then
  echo "error: question-bank.md not found in $src" >&2
  exit 1
fi

mkdir -p "$(dirname "$dest")"

if [[ -e "$dest" && ! -L "$dest" ]]; then
  echo "error: $dest exists and is not a symlink; move it away first" >&2
  exit 1
fi

ln -sfn "$src" "$dest"
echo "linked: $dest -> $src"
