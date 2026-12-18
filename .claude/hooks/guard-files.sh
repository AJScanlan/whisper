#!/usr/bin/env bash
# PreToolUse hook for Edit, Write and NotebookEdit. Asks the user before
# Claude changes a file that carries a privacy claim or enforces a gate.
# It never blocks: the user can still approve. Everything else passes.
#
#   Package.swift and    only when an edit adds a .package(...) dependency or
#   Package@swift-*.swift  a binaryTarget (CLAUDE.md: no new dependency
#                        without an ADR). Names match without case.
#   Package.resolved,    dependency set (D-9)
#   scripts/dependency-allowlist.txt
#   *.entitlements       capabilities; PROCESS gate: unchanged unless the
#   PrivacyInfo.xcprivacy  PR says so
#   Info.plist           ATS exceptions and usage strings live here
#   .githooks/, scripts/check-*.sh, scripts/test-check-*.sh,
#   .claude/settings*.json, .claude/hooks/,
#   .github/workflows/   the gates themselves and their tests
set -euo pipefail

input="$(cat)"
path="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // ""' <<<"$input")"
[[ -n "$path" ]] || exit 0

root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
rel="${path#"$root"/}"
name="$(basename "$path")"

ask() {
  jq -n --arg reason "$1" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "ask",
      permissionDecisionReason: $reason
    }
  }'
  exit 0
}

# Count .package( calls and binaryTarget mentions, ignoring // comments.
# grep exits 1 on no match, which pipefail would turn into a hook failure.
count_packages() {
  { grep -v '^[[:space:]]*//' || true; } | { grep -oE '\.package\(|binaryTarget' || true; } | wc -l | tr -d ' '
}

# macOS's file system ignores case, so package.swift is a manifest too.
shopt -s nocasematch
case "$name" in
  Package.swift | Package@swift*.swift)
    tool="$(jq -r '.tool_name' <<<"$input")"
    if [[ "$tool" == "Write" ]]; then
      before=0
      [[ -f "$path" ]] && before="$(count_packages <"$path")"
      after="$(jq -r '.tool_input.content // ""' <<<"$input" | count_packages)"
    else
      before="$(jq -r '.tool_input.old_string // ""' <<<"$input" | count_packages)"
      after="$(jq -r '.tool_input.new_string // ""' <<<"$input" | count_packages)"
    fi
    if (( after > before )); then
      ask "$rel: this adds a package dependency or binary target. CLAUDE.md: no new dependency without an ADR (D-9)."
    fi
    ;;
  Package.resolved)
    ask "$rel: the resolved dependency set changes. Every dependency needs an ADR (D-9)." ;;
  *.entitlements | PrivacyInfo.xcprivacy)
    ask "$rel: entitlements and the privacy manifest stay unchanged unless the PR says so (PROCESS.md, Gates)." ;;
  Info.plist)
    ask "$rel: Info.plist holds ATS exceptions and usage strings, which the privacy claims depend on." ;;
esac

case "$rel" in
  .githooks/* | scripts/check-*.sh | scripts/dependency-allowlist.txt | scripts/test-check-*.sh | .claude/hooks/* | .claude/settings.json | .claude/settings.local.json | .github/workflows/*)
    ask "$rel: this file enforces a gate. A change here can loosen the checks on every later change." ;;
esac

exit 0
