# shellcheck shell=bash

# Modular prompt entry point. Source this file from ~/.bashrc.

__mp_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
__mp_config="${MP_CONFIG:-$__mp_dir/config/prompt.json}"

__mp_show_path=1
__mp_show_git=1
__mp_show_exit_code=1
__mp_git_detached_sha=1
__mp_path_color="34"
__mp_git_color="36"
__mp_exit_color="31"
__mp_separator=" "

__mp_trim_quotes() {
  local value="$1"
  value="${value%\"}"
  value="${value#\"}"
  printf '%s' "$value"
}

__mp_load_config() {
  local line key value
  [[ -r "$__mp_config" ]] || return 0
  while IFS= read -r line; do
    if [[ "$line" =~ ^[[:space:]]*\"([a-z_]+)\"[[:space:]]*:[[:space:]]*(true|false|[0-9]+|\"[^\"]*\")[[:space:]]*,?[[:space:]]*$ ]]; then
      key="${BASH_REMATCH[1]}"
      value="${BASH_REMATCH[2]}"
      case "$key" in
        show_path) [[ "$value" == "true" ]] && __mp_show_path=1 || __mp_show_path=0 ;;
        show_git) [[ "$value" == "true" ]] && __mp_show_git=1 || __mp_show_git=0 ;;
        show_exit_code) [[ "$value" == "true" ]] && __mp_show_exit_code=1 || __mp_show_exit_code=0 ;;
        git_detached_sha) [[ "$value" == "true" ]] && __mp_git_detached_sha=1 || __mp_git_detached_sha=0 ;;
        path_color|git_color|exit_color|separator)
          value="$(__mp_trim_quotes "$value")"
          printf -v "__mp_${key}" '%s' "$value"
          ;;
      esac
    fi
  done < "$__mp_config"
}

__mp_prompt_command() {
  local status=$?
  local prompt=""
  local segment=""

  __mp_load_config

  if (( __mp_show_path )); then
    segment="$(__mp_segment_path)"
    prompt+="\[\e[${__mp_path_color}m\]${segment}\[\e[0m\]"
  fi

  if (( __mp_show_git )); then
    segment="$(__mp_segment_git "$__mp_git_detached_sha")"
    if [[ -n "$segment" ]]; then
      prompt+="${__mp_separator}\[\e[${__mp_git_color}m\]${segment}\[\e[0m\]"
    fi
  fi

  if (( __mp_show_exit_code )) && (( status != 0 )); then
    prompt+="${__mp_separator}\[\e[${__mp_exit_color}m\]exit ${status}\[\e[0m\]"
  fi

  PS1="${prompt} \$ "
  return "$status"
}

__mp_install_hook() {
  local hook="__mp_prompt_command"
  case ";${PROMPT_COMMAND:-};" in
    *";${hook};"*) ;;
    *) PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }${hook}" ;;
  esac
}

# shellcheck source=/dev/null
source "$__mp_dir/segments.sh"

__mp_load_config
__mp_install_hook
