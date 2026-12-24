# junior-prompt

A small two-line Bash prompt for junior shell users who want time and directory without a prompt framework. The prompt reads a short YAML file and falls back to safe defaults when the file is missing.

## What it does
- Shows `HH:MM` and the current directory on the first line.
- Shows `$` on the second line, with an optional Git branch.
- Keeps colors off by default so copied output stays plain.
- Reads `config/prompt.yml` or `$PROMPT_CONFIG`.
- Works in non-interactive shells without setting `PS1`.

## Files
- `.bashrc`: snippet to source the prompt.
- `lib/prompt.sh`: prompt functions.
- `config/prompt.yml`: defaults.
- `tests/run_tests.sh`: shell tests.

## Usage
```bash
export PROMPT_CONFIG="$HOME/.config/bash-prompt/config.yml"
source /path/to/lib/prompt.sh
enable_prompt
```
Or copy the `.bashrc` snippet and adjust the path.

Sample prompt:
```
14:07 ~/projects/notes
$
```

## Edge cases
- Missing config: uses `%H:%M`, `~`, and `$`.
- Not a Git repo: hides the branch segment.
- Narrow terminals: directory is shortened with `...` when longer than 32 characters.
- Bad config line: ignored with a warning on stderr.

## Tests
```bash
bash tests/run_tests.sh
```
No network access or package installs are needed.
