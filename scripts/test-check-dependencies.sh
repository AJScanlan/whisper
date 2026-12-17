#!/usr/bin/env bash
# Self-test for scripts/check-dependencies.sh. A broken checker would pass
# every dependency set, so scripts/ci.sh runs this first. Each case builds a
# throwaway repo with a known allowlist and Package.resolved files, and fails
# if the checker passes a set it should reject, or rejects one it should pass
# (SP-10, T10, D-9).
#
#   scripts/test-check-dependencies.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

grdb='grdb.swift https://github.com/groue/GRDB.swift.git'
ledgerkit='ledgerkit https://github.com/AJScanlan/LedgerKit.git'
collections='swift-collections https://github.com/apple/swift-collections.git'

failures=0
fail() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

if [[ ! -f "$here/check-dependencies.sh" ]]; then
  printf 'FAIL: scripts/check-dependencies.sh does not exist.\n' >&2
  exit 1
fi

# Writes a Package.resolved at $1 with one pin per remaining argument, each
# "<identity> <location> <version>".
write_resolved() {
  local path="$1"; shift
  mkdir -p "$(dirname "$path")"
  {
    printf '{\n  "originHash" : "0000",\n  "pins" : [\n'
    local first=1 identity location version
    for pin in "$@"; do
      read -r identity location version <<<"$pin"
      (( first )) || printf ',\n'
      first=0
      printf '    {\n      "identity" : "%s",\n      "kind" : "remoteSourceControl",\n' "$identity"
      printf '      "location" : "%s",\n' "$location"
      printf '      "state" : {\n        "revision" : "%040d",\n        "version" : "%s"\n      }\n    }' 0 "$version"
    done
    printf '\n  ],\n  "version" : 3\n}\n'
  } >"$path"
}

# Creates a repo for case $1 that matches its allowlist: the current two pins,
# a comment and a blank line. Prints its path.
new_repo() {
  local repo="$tmp/$1"
  mkdir -p "$repo/scripts" "$repo/Whisper.xcodeproj"
  cp "$here/check-dependencies.sh" "$repo/scripts/"
  cat >"$repo/scripts/dependency-allowlist.txt" <<EOF
# identity location ref
$grdb D-26

$ledgerkit D-14
EOF
  write_resolved "$repo/Package.resolved" "$grdb 7.12.1" "$ledgerkit 0.1.0"
  printf '// !$*UTF8*$!\n{ objects = { }; }\n' >"$repo/Whisper.xcodeproj/project.pbxproj"
  git -C "$repo" init -q
  printf '%s\n' "$repo"
}

# Runs the checker in repo $1, then stages everything so it counts as
# committed. Sets $status and $output.
run_check() {
  git -C "$1" add -A
  set +e
  output="$(cd "$1" && scripts/check-dependencies.sh 2>&1)"
  status=$?
  set -e
}

# Case $1 must be rejected with exit 1, and the output must name $2.
expect_reject() {
  run_check "$tmp/$1"
  (( status == 1 )) || fail "$1: exited $status, want 1. Output:
$output"
  grep -qF -- "$2" <<<"$output" || fail "$1: output does not name $2. Output:
$output"
}

# The allowed set passes, including a version bump of an allowed package.
repo="$(new_repo version-bump)"
write_resolved "$repo/Package.resolved" "$grdb 7.12.1" "$ledgerkit 0.1.3"
run_check "$repo"
(( status == 0 )) || fail "version-bump: exited $status, want 0. Output:
$output"

# A package that the allowlist doesn't name.
repo="$(new_repo unlisted-package)"
write_resolved "$repo/Package.resolved" "$grdb 7.12.1" "$ledgerkit 0.1.0" "$collections 1.2.0"
expect_reject unlisted-package swift-collections

# An allowed identity fetched from somewhere else, such as a fork.
repo="$(new_repo fork-swap)"
write_resolved "$repo/Package.resolved" "$grdb 7.12.1" \
  "ledgerkit https://github.com/someone-else/LedgerKit.git 0.1.0"
expect_reject fork-swap ledgerkit

# An allowlist entry that nothing resolves any more.
repo="$(new_repo stale-entry)"
printf '%s D-9\n' "$collections" >>"$repo/scripts/dependency-allowlist.txt"
expect_reject stale-entry swift-collections

# A second committed Package.resolved, as Xcode writes for a workspace.
repo="$(new_repo workspace-resolved)"
write_resolved "$repo/Whisper.xcworkspace/xcshareddata/swiftpm/Package.resolved" \
  "$grdb 7.12.1" "$ledgerkit 0.1.0" "$collections 1.2.0"
expect_reject workspace-resolved swift-collections

# A remote package added to the Xcode project instead of the local package.
repo="$(new_repo project-package)"
cat >"$repo/Whisper.xcodeproj/project.pbxproj" <<'EOF'
// !$*UTF8*$!
{ objects = {
  AA0000000000000000000001 /* XCRemoteSwiftPackageReference "swift-collections" */ = {
    isa = XCRemoteSwiftPackageReference;
    repositoryURL = "https://github.com/apple/swift-collections.git";
  };
}; }
EOF
expect_reject project-package XCRemoteSwiftPackageReference

if (( failures > 0 )); then
  printf '%d check(s) failed.\n' "$failures" >&2
  exit 1
fi
printf 'check-dependencies.sh self-test passed (1 allowed set passed, 5 rejected).\n'
