#!/usr/bin/env bash
# PreToolUse hook for Bash. Blocks commands that skip or switch off the
# repo's git hooks: CLAUDE.md says never bypass them, and a rule written
# only in prose does not stop an agent. Exit 2 blocks the call and sends
# stderr back to Claude.
#
# Blocked, in any git segment of the command:
#   --no-verify                    (commit, push, merge, rebase, am, ...)
#   -n on git commit               (short for --no-verify; on push it means
#                                   --dry-run, so push -n is allowed)
#   core.hooksPath set to anything but .githooks, via -c or git config
set -euo pipefail

command="$(jq -r '.tool_input.command // ""')"

# A commit message can mention these flags harmlessly, so drop heredoc
# bodies and -m/--message arguments before looking. Every other quote is
# only unwrapped, so "--no-verify" in quotes is still seen.
stripped="$(printf '%s' "$command" | perl -0pe '
  s/<<-?\s*([\x27"]?)(\w+)\1.*?^\s*\2\s*$//gms;
  s/(?<!\S)(-[a-zA-Z]*m|--message)(?:\s+|=)?(\x27[^\x27]*\x27|"(?:\\.|[^"\\])*")/$1/g;
  s/[\x27"]//g;
')"

block() {
  printf 'Blocked by .claude/hooks/guard-bash.sh: %s\n' "$1" >&2
  printf 'CLAUDE.md: "Don'\''t bypass the hook with --no-verify." Fix what the hook reports instead, or ask the user.\n' >&2
  exit 2
}

# Look at each simple command on its own, so a flag that belongs to one
# command (git add -n) is not blamed on another (git commit).
while IFS= read -r segment; do
  [[ "$segment" =~ (^|[[:space:]/])git([[:space:]]|$) ]] || continue

  if [[ "$segment" =~ (^|[[:space:]])--no-verify([[:space:]=]|$) ]]; then
    block "git with --no-verify skips the repo's git hooks."
  fi

  if [[ "$segment" =~ (^|[[:space:]])commit([[:space:]]|$) ]] &&
     [[ "$segment" =~ (^|[[:space:]])-[a-zA-Z]*n[a-zA-Z]*([[:space:]]|$) ]]; then
    block "git commit -n is --no-verify and skips the commit-msg hook."
  fi

  if [[ "$segment" =~ core\.hooksPath ]] &&
     ! [[ "$segment" =~ core\.hooksPath[[:space:]=]+\.githooks/?([[:space:]]|$) ]]; then
    block "changing core.hooksPath away from .githooks switches the repo's git hooks off."
  fi
done < <(printf '%s\n' "$stripped" | perl -pe 's/&&|\|\||[;|&]/\n/g')

exit 0
