#!/usr/bin/env bash
# Self-test for scripts/check-privacy.sh. Until Whisper has Swift code, a
# scan of the repo passes trivially, so CI also runs this: it builds a
# throwaway repo with known violations and known clean lines, and fails if
# the checker misses one or flags one it shouldn't.
#
#   scripts/test-check-privacy.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/scripts" "$tmp/Sources/Domain" "$tmp/Sources/NetworkEgress" "$tmp/Tests/DomainTests"
cp "$here/check-privacy.sh" "$tmp/scripts/"
git -C "$tmp" init -q

# One violation per line. "rule" is what the checker must report.
cat >"$tmp/Sources/Domain/Bad.swift" <<'EOF'
@preconcurrency import Network
import class WebKit.WKWebView
import FirebaseAnalytics
@_exported import Sentry
let session = URLSession.shared
let monitor = NWPathMonitor()
logger.info("user said \(text, privacy: .public)")
os_log("%{public}@", text)
NSLog("message %@", text)
print(text)
    debugPrint(text)
EOF
expected_rules='egress egress telemetry telemetry egress egress log log log log log'

# Lines that look close to a rule but must pass.
cat >"$tmp/Sources/Domain/Good.swift" <<'EOF'
import Foundation
import OSLog
import BackgroundAssets
// URLSession is not allowed here; a comment may say so
let stub = MyURLSessionStub()
logger.info("user said \(text)")
logger.info("\(count, privacy: .public) events") // privacy-check: allow log count only, no content
formatter.print(value)
let fingerprint = 1
func blueprint() {}
EOF

# Networking is allowed in NetworkEgress, and print in tests.
cat >"$tmp/Sources/NetworkEgress/Client.swift" <<'EOF'
import Network
let session = URLSession(configuration: .ephemeral)
EOF
cat >"$tmp/Tests/DomainTests/DomainTests.swift" <<'EOF'
print("debug output in a test")
EOF

git -C "$tmp" add -A

failures=0
fail() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

# The whole-repo scan must report exactly the Bad.swift lines, in order.
set +e
output="$("$tmp/scripts/check-privacy.sh" 2>&1)"
status=$?
set -e

(( status == 1 )) || fail "whole-repo scan exited $status, want 1"

line=0
for rule in $expected_rules; do
  line=$((line + 1))
  grep -q "^Sources/Domain/Bad.swift:$line: $rule:" <<<"$output" ||
    fail "missed $rule on Bad.swift line $line"
done

findings="$(grep -c '^[^ ]*:[0-9]*: [a-z]*:' <<<"$output" || true)"
want="$(wc -w <<<"$expected_rules" | tr -d ' ')"
(( findings == want )) || fail "reported $findings findings, want $want:
$output"

# Explicit file arguments, relative to another directory, must work too.
( cd "$tmp/Sources" && ../scripts/check-privacy.sh Domain/Good.swift ) ||
  fail "Good.swift flagged when passed as a relative path"

if (( failures > 0 )); then
  printf '%d check(s) failed.\n' "$failures" >&2
  exit 1
fi
printf 'check-privacy.sh self-test passed (%s violations caught, clean lines passed).\n' "$want"
