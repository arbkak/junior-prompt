#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=../lib/prompt.sh
. "$REPO_DIR/lib/prompt.sh"

failures=0
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

check() {
  local name="$1"
  local actual="$2"
  local expected="$3"
  if [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s: expected [%s] got [%s]\n' "$name" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

check_contains() {
  local name="$1"
  local haystack="$2"
  local needle="$3"
  case "$haystack" in
    *"$needle"*) printf 'ok - %s\n' "$name" ;;
    *)
      printf 'not ok - %s: missing [%s]\n' "$name" "$needle" >&2
      failures=$((failures + 1))
      ;;
  esac
}

PROMPT_CONFIG="$tmp/missing.yml"
load_prompt_config
check "missing config keeps time format" "$PROMPT_TIME_FORMAT" "%H:%M"
check "missing config keeps git on" "$PROMPT_SHOW_GIT" "1"

cat > "$tmp/custom.yml" <<'YAML'
time_format: "%I:%M %p"
show_git: "0"
max_dir: "12"
YAML

PROMPT_CONFIG="$tmp/custom.yml"
load_prompt_config
check "custom time format" "$PROMPT_TIME_FORMAT" "%I:%M %p"
check "custom show_git" "$PROMPT_SHOW_GIT" "0"
check "custom max_dir" "$PROMPT_MAX_DIR" "12"

PROMPT_SHOW_GIT="0"
check "git hidden when disabled" "$(prompt_git_branch)" ""

mkdir -p "$tmp/a/very/long/directory/name"
cd "$tmp/a/very/long/directory/name" || exit 1
PROMPT_MAX_DIR="12"
dir_text="$(prompt_dir)"
check "long directory is shortened" "${dir_text:0:3}" "..."
if [ "${#dir_text}" -le 12 ]; then
  printf 'ok - shortened directory fits limit\n'
else
  printf 'not ok - shortened directory exceeds limit\n' >&2
  failures=$((failures + 1))
fi

PROMPT_TIME_FORMAT="%H:%M"
render_output="$(render_prompt)"
check_contains "render has first line time" "$render_output" ":"
check_contains "render has prompt marker" "$render_output" "\$ "

enable_prompt
first_command="$PROMPT_COMMAND"
enable_prompt
check "enable_prompt is idempotent" "$PROMPT_COMMAND" "$first_command"

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all tests passed\n'
