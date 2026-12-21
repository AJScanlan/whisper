#!/usr/bin/env bash
# Self-test for the Claude Code privacy hook, .claude/hooks/privacy-scan.sh.
# A hook that never fires passes everything, so this proves it catches Swift
# that an agent writes through Bash (heredoc, in-place edit, written and
# committed in one command) as well as through Edit and Write, and that it
# stays quiet on clean files. It builds a throwaway repo and feeds the hook
# the JSON that Claude Code sends on stdin.
#
#   scripts/test-check-privacy-hook.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/scripts" "$tmp/.claude/hooks" "$tmp/Sources/Domain" "$tmp/Sources/NetworkEgress"
cp "$here/check-privacy.sh" "$tmp/scripts/"
cp "$here/../.claude/hooks/privacy-scan.sh" "$tmp/.claude/hooks/"

g() { git -C "$tmp" -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false "$@"; }
g init -q
cat >"$tmp/Sources/Domain/Existing.swift" <<'EOF'
import OSLog
let logger = Logger()
func greet(_ text: String) { logger.info("said \(text)") }
EOF
g add -A
g commit -q -m "chore: base"
g update-ref refs/remotes/origin/main HEAD

failures=0
fail() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

# expect <want-status> <want-in-stderr or ""> <name> <hook-json>
expect() {
  local status output
  set +e
  output="$(printf '%s' "$4" | CLAUDE_PROJECT_DIR="$tmp" "$tmp/.claude/hooks/privacy-scan.sh" 2>&1)"
  status=$?
  set -e
  (( status == $1 )) || fail "$3: exit $status, want $1: $output"
  [[ -z "$2" || "$output" == *"$2"* ]] || fail "$3: output lacks '$2': $output"
}
bash_call='{"tool_name":"Bash","tool_input":{"command":"(the command the agent ran)"}}'
write_call() { printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$1"; }

expect 0 "" "Bash, branch unchanged" "$bash_call"

# A heredoc adds an untracked file with a forbidden import.
cat >"$tmp/Sources/Domain/Net.swift" <<'EOF'
import Network
EOF
expect 2 "Sources/Domain/Net.swift:1: egress" "Bash heredoc, import Network" "$bash_call"
# The same file from a command that then exited non-zero (PostToolUseFailure).
expect 2 "Sources/Domain/Net.swift:1: egress" "Bash failed after writing" \
  '{"hook_event_name":"PostToolUseFailure","tool_name":"Bash","tool_input":{"command":"(write, then fail)"},"error":"Exit code 1"}'
rm "$tmp/Sources/Domain/Net.swift"

# An in-place edit of a tracked file adds a public interpolation.
perl -pi -e 's/said \\\(text\)/said \\(text, privacy: .public)/' "$tmp/Sources/Domain/Existing.swift"
grep -q 'privacy: .public' "$tmp/Sources/Domain/Existing.swift" || fail "setup: in-place edit did not apply"
expect 2 "Sources/Domain/Existing.swift:3: log" "Bash in-place edit, public log" "$bash_call"
g checkout -q -- Sources/Domain/Existing.swift

# Written and committed in one command, so the tree is clean afterwards.
printf 'func f(_ text: String) { print(text) }\n' >"$tmp/Sources/Domain/Committed.swift"
g add -A
g commit -q -m "feat: committed"
expect 2 "Sources/Domain/Committed.swift:1: log" "Bash write and commit" "$bash_call"
g reset -q --hard origin/main

# Clean Swift, and networking where it is allowed, pass.
cat >"$tmp/Sources/Domain/Clean.swift" <<'EOF'
import OSLog
func note(_ text: String) { Logger().debug("got \(text)") }
EOF
printf 'import Network\nlet session = URLSession(configuration: .ephemeral)\n' >"$tmp/Sources/NetworkEgress/Client.swift"
expect 0 "" "Bash, clean files and NetworkEgress" "$bash_call"

# With no origin/main, the hook still scans the working tree against HEAD.
g update-ref -d refs/remotes/origin/main
printf 'import FirebaseAnalytics\n' >"$tmp/Sources/Domain/Sdk.swift"
expect 2 "Sources/Domain/Sdk.swift:1: telemetry" "Bash without origin/main" "$bash_call"

# Edit and Write scan only the file they name.
expect 2 "Sources/Domain/Sdk.swift:1: telemetry" "Write, bad file" "$(write_call "$tmp/Sources/Domain/Sdk.swift")"
expect 0 "" "Write, clean file" "$(write_call "$tmp/Sources/Domain/Clean.swift")"
expect 0 "" "Write, not Swift" "$(write_call "$tmp/README.md")"

if (( failures > 0 )); then
  printf '%d privacy hook self-test failure(s)\n' "$failures" >&2
  exit 1
fi
echo "privacy hook self-test passed"
