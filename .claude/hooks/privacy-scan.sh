#!/usr/bin/env bash
# PostToolUse hook for Edit and Write. Runs scripts/check-privacy.sh on the
# Swift file Claude just changed. The edit has already happened, so this
# cannot undo it: exit 2 sends the findings back to Claude to fix at once.
set -euo pipefail

path="$(jq -r '.tool_input.file_path // ""')"
[[ "$path" == *.swift ]] || exit 0

root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"
"$root/scripts/check-privacy.sh" "$path" || exit 2
