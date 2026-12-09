#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bashrc="${HOME}/.bashrc"
marker="# modular prompt"

if [[ ! -f "$bashrc" ]]; then
  : > "$bashrc"
fi

if grep -Fq "$marker" "$bashrc"; then
  printf 'prompt hook already present in %s\n' "$bashrc"
  exit 0
fi

{
  printf '\n%s\n' "$marker"
  printf 'source %q\n' "$repo_dir/prompt.sh"
} >> "$bashrc"

printf 'added prompt hook to %s\n' "$bashrc"
