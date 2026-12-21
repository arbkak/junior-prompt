#!/usr/bin/env bash
# Two-line prompt: time and directory, then a plain dollar sign.

PROMPT_TIME_FORMAT="${PROMPT_TIME_FORMAT:-%H:%M}"
PROMPT_SHOW_GIT="${PROMPT_SHOW_GIT:-1}"
PROMPT_MAX_DIR="${PROMPT_MAX_DIR:-32}"

load_prompt_config() {
  PROMPT_TIME_FORMAT="%H:%M"
  PROMPT_SHOW_GIT="1"
  PROMPT_MAX_DIR="32"

  local config_file="${1:-${PROMPT_CONFIG:-}}"
  [ -n "$config_file" ] && [ -r "$config_file" ] || return 0

  local line key value
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%#*}"
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [ -z "$line" ] && continue
    key="${line%%:*}"
    value="${line#*:}"
    key="${key%"${key##*[![:space:]]}"}"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%\"}"
    value="${value#\"}"
    case "$key" in
      time_format) [ -n "$value" ] && PROMPT_TIME_FORMAT="$value" ;;
      show_git) PROMPT_SHOW_GIT="$value" ;;
      max_dir) PROMPT_MAX_DIR="$value" ;;
    esac
  done < "$config_file"
}

prompt_time() {
  date +"${PROMPT_TIME_FORMAT:-%H:%M}"
}

prompt_dir() {
  local dir="${PWD/#$HOME/~}"
  local max="${PROMPT_MAX_DIR:-32}"
  if [ "${#dir}" -gt "$max" ]; then
    dir="...${dir: -$((max - 3))}"
  fi
  printf '%s' "$dir"
}

prompt_git_branch() {
  [ "${PROMPT_SHOW_GIT:-1}" = "1" ] || return 0
  command -v git >/dev/null 2>&1 || return 0
  local branch
  branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" || return 0
  [ -n "$branch" ] && [ "$branch" != "HEAD" ] || return 0
  printf ' (%s)' "$branch"
}

render_prompt() {
  local time_text dir_text branch_text
  time_text="$(prompt_time)"
  dir_text="$(prompt_dir)"
  branch_text="$(prompt_git_branch)"
  printf '%s %s%s\n$ ' "$time_text" "$dir_text" "$branch_text"
}

build_prompt() {
  local time_text dir_text branch_text
  time_text="$(prompt_time)"
  dir_text="$(prompt_dir)"
  branch_text="$(prompt_git_branch)"
  PS1="${time_text} ${dir_text}${branch_text}\n\$ "
}

enable_prompt() {
  load_prompt_config
  PROMPT_COMMAND="build_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
}
