# shellcheck shell=bash

__mp_segment_path() {
  local path="$PWD"
  if [[ -n "${HOME:-}" && "$path" == "$HOME"* ]]; then
    path="~${path#"$HOME"}"
  fi
  printf '%s' "$path"
}

__mp_segment_git() {
  local detached="${1:-1}"
  local branch
  command -v git >/dev/null 2>&1 || return 0
  git -C "$PWD" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
  branch="$(git -C "$PWD" symbolic-ref --short -q HEAD 2>/dev/null)" || branch=""
  if [[ -z "$branch" ]]; then
    branch="$(git -C "$PWD" rev-parse --abbrev-ref HEAD 2>/dev/null)" || return 0
  fi
  if [[ "$branch" == "HEAD" ]]; then
    (( detached )) || return 0
    branch="$(git -C "$PWD" rev-parse --short HEAD 2>/dev/null)" || return 0
    branch="@${branch}"
  fi
  printf '(%s)' "$branch"
}
