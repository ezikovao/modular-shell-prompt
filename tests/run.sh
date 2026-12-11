#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

check() {
  local name="$1"
  shift
  if "$@"; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    failures=$((failures + 1))
  fi
}

test_config_parser() {
  local tmp
  tmp="$(mktemp)"
  printf '%s\n' '{"show_git": false, "separator": " | "}' > "$tmp"
  (
    # shellcheck source=/dev/null
    MP_CONFIG="$tmp" source "$repo_dir/prompt.sh"
    [[ "$__mp_show_git" -eq 0 ]]
    [[ "$__mp_separator" == " | " ]]
  )
  rm -f "$tmp"
}

test_config_fallback() {
  local tmp
  tmp="$(mktemp)"
  printf '%s\n' 'not json' > "$tmp"
  (
    # shellcheck source=/dev/null
    MP_CONFIG="$tmp" source "$repo_dir/prompt.sh"
    [[ "$__mp_show_git" -eq 1 ]]
    [[ "$__mp_show_path" -eq 1 ]]
  )
  rm -f "$tmp"
}

test_path_segment() {
  local root
  root="$(mktemp -d)"
  mkdir -p "$root/projects"
  (
    HOME="$root"
    cd "$root/projects" || exit 1
    # shellcheck source=/dev/null
    source "$repo_dir/prompt.sh"
    [[ "$(__mp_segment_path)" == "~/projects" ]]
  )
  rm -rf "$root"
}

test_git_segment() {
  local root
  root="$(mktemp -d)"
  (
    cd "$root" || exit 1
    git init -q
    git symbolic-ref HEAD refs/heads/feature
    # shellcheck source=/dev/null
    source "$repo_dir/prompt.sh"
    [[ "$(__mp_segment_git 1)" == "(feature)" ]]
  )
  rm -rf "$root"
}

check "config parser" test_config_parser
check "config fallback" test_config_fallback
check "path segment" test_path_segment
check "git segment" test_git_segment

if (( failures > 0 )); then
  printf '%d test(s) failed\n' "$failures"
  exit 1
fi

printf 'all tests passed\n'
