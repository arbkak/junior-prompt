# shellcheck shell=bash
# Add this snippet to ~/.bashrc after other prompt settings.

PROMPT_CONFIG="${PROMPT_CONFIG:-$HOME/.config/bash-prompt/config.yml}"
PROMPT_LIB="${PROMPT_LIB:-$HOME/.config/bash-prompt/lib/prompt.sh}"

if [ -r "$PROMPT_LIB" ]; then
  # shellcheck source=lib/prompt.sh
  . "$PROMPT_LIB"
  enable_prompt
fi
