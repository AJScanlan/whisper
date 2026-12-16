#!/usr/bin/env bash
# Checks one Conventional Commits header (the first line of a commit message,
# or a PR title). Used by .githooks/commit-msg and .github/workflows/pr-title.yml.
#
#   scripts/check-commit-msg.sh "feat(storage): shred keys on delete"
#
# Rules live in CONTRIBUTING.md#commits. Keep the two in step.
set -euo pipefail

header="${1-}"

# Git's own messages and autosquash markers pass untouched.
case "$header" in
  "Merge "* | "Revert \""* | "fixup! "* | "squash! "* | "amend! "*) exit 0 ;;
esac

types='feat|fix|perf|refactor|test|docs|build|ci|chore|revert|style'
pattern="^(${types})(\([a-z0-9-]+\))?!?: [^ ].*$"

fail() {
  printf 'Bad header: %s\n  %s\n' "$header" "$1" >&2
  printf 'Expected: <type>[(scope)][!]: <description>, for example\n' >&2
  printf '  feat(chat): stream tokens into the transcript\n' >&2
  printf 'Types: %s. See CONTRIBUTING.md#commits.\n' "${types//|/, }" >&2
  exit 1
}

[[ "$header" =~ $pattern ]] || fail "does not match <type>[(scope)][!]: <description>"
(( ${#header} <= 72 )) || fail "is ${#header} characters; keep it to 72"

description="${header#*: }"
[[ "$description" == *. ]] && fail "description ends with a full stop"

exit 0
