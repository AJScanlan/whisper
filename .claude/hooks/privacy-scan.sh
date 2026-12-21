#!/usr/bin/env bash
# PostToolUse hook for Edit, Write and Bash, and PostToolUseFailure hook for
# Bash: a command that exits non-zero fires only the failure event, and may
# have written files before it failed. Runs scripts/check-privacy.sh on the
# Swift that Claude just changed. The change has already happened, so this
# cannot undo it: exit 2 sends the findings back to Claude to fix at once.
#
#   Edit, Write  the one file in tool_input.file_path.
#   Bash         a command can write any file (heredocs, sed -i, scripts),
#                and the tool input does not say which. So scan every Swift
#                file this branch changes: commits since it left origin/main,
#                staged and unstaged edits, and untracked files git doesn't
#                ignore. That is the set the PR will carry, and it includes a
#                file written and committed in the same command.
set -euo pipefail

input="$(cat)"
# The same root check-privacy.sh uses, so its repo-relative rules (the
# NetworkEgress exemption, Tests/) still apply under a symlinked path.
root="$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --show-toplevel)"

files=()
case "$(jq -r '.tool_name // ""' <<<"$input")" in
  Bash)
    base="$(git -C "$root" merge-base HEAD origin/main 2>/dev/null || git -C "$root" rev-parse HEAD)"
    while IFS= read -r -d '' f; do files+=("$root/$f"); done < <(
      git -C "$root" diff -z --name-only --diff-filter=d "$base" -- '*.swift'
      git -C "$root" ls-files -z --others --exclude-standard -- '*.swift'
    )
    ;;
  *)
    path="$(jq -r '.tool_input.file_path // ""' <<<"$input")"
    [[ "$path" == *.swift ]] && files=("$path")
    ;;
esac

(( ${#files[@]} > 0 )) || exit 0
"$root/scripts/check-privacy.sh" "${files[@]}" || exit 2
