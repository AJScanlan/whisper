#!/usr/bin/env bash
# The dependency gate (SP-10, T10, D-9). Every package Whisper resolves must
# be one that a decision approved, and nothing else may slip in beside it.
#
#   scripts/check-dependencies.sh
#
# It fails when:
#   - a committed Package.resolved, at the root or anywhere else such as a
#     workspace's xcshareddata, pins an identity and location that
#     scripts/dependency-allowlist.txt doesn't list. A listed identity at
#     another location, such as a fork, counts as unlisted.
#   - an allowlist entry matches no pin. The list must equal what ships, so
#     a removed package takes its entry with it.
#   - a committed Package.resolved isn't JSON with "version" 2 or 3 and a
#     "pins" array. An unknown format fails closed instead of yielding no pins.
#   - the Xcode project declares a remote package (XCRemoteSwiftPackageReference).
#     Packages reach the app only through the root Package.swift.
#   - any manifest is tracked besides the root Package.swift: one in a
#     subfolder, whose dependencies no committed Package.resolved records, or
#     a version-specific Package@swift-*.swift, which SwiftPM would read
#     instead. Names match without case, as macOS's file system does.
#   - a tracked manifest mentions binaryTarget. A binary target's
#     artifact never appears in Package.resolved, and none is approved.
#
# Versions are not checked: a bump of an allowed package needs no ADR.
# Allowlist lines are "<identity> <location> <ref>", where ref is the D-id or
# ADR that approved the package. Blank lines and lines starting with # are
# ignored. Exits 1 on any finding, 2 on a malformed allowlist.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

allowlist=scripts/dependency-allowlist.txt
[[ -f "$allowlist" ]] || { echo "error: $allowlist is missing" >&2; exit 2; }

# "<identity> <location>" for each entry, after checking every line has a ref.
allowed=""
lineno=0
while IFS= read -r line || [[ -n "$line" ]]; do
  lineno=$((lineno + 1))
  case "$line" in '' | '#'*) continue ;; esac
  read -r identity location ref _ <<<"$line"
  if [[ -z "${ref:-}" ]]; then
    echo "error: $allowlist:$lineno: want \"<identity> <location> <ref>\", got: $line" >&2
    exit 2
  fi
  allowed+="$identity $location"$'\n'
done <"$allowlist"
allowed="$(printf '%s' "$allowed" | sort -u)"

findings=0
finding() { echo "error: $1" >&2; findings=$((findings + 1)); }

# Every pin in every committed Package.resolved, as "<identity> <location>".
resolved_pins=""
while IFS= read -r -d '' file; do
  if ! jq -e '(.version == 2 or .version == 3) and (.pins | type == "array")' "$file" >/dev/null 2>&1; then
    finding "$file: not a Package.resolved this check reads (JSON with \"version\" 2 or 3 and a \"pins\" array). Regenerate it with Xcode 15 or later."
    continue
  fi
  pins="$(jq -r '.pins[] | "\(.identity) \(.location)"' "$file")"
  while IFS= read -r pin; do
    [[ -n "$pin" ]] || continue
    if ! grep -qxF -- "$pin" <<<"$allowed"; then
      finding "$file: ${pin%% *} (${pin#* }) is not on $allowlist. A new package needs an ADR and an allowlist entry (D-9)."
    fi
    resolved_pins+="$pin"$'\n'
  done <<<"$pins"
done < <(git ls-files -z -- 'Package.resolved' '*/Package.resolved')

while IFS= read -r entry; do
  [[ -n "$entry" ]] || continue
  if ! grep -qxF -- "$entry" <<<"$resolved_pins"; then
    finding "$allowlist: ${entry%% *} (${entry#* }) matches no pin in any committed Package.resolved. Remove the stale entry."
  fi
done <<<"$allowed"

while IFS= read -r -d '' project; do
  while IFS= read -r match; do
    finding "$project:${match%%:*}: XCRemoteSwiftPackageReference. Add packages to Package.swift, not the Xcode project."
  done < <(grep -n 'isa = XCRemoteSwiftPackageReference' "$project" || true)
done < <(git ls-files -z -- '*.pbxproj')

while IFS= read -r -d '' manifest; do
  if [[ "$manifest" != Package.swift ]]; then
    finding "$manifest: the root Package.swift must be the only manifest. A nested one has dependencies no committed Package.resolved records, and SwiftPM reads a version-specific one instead of Package.swift."
  fi
  while IFS= read -r match; do
    finding "$manifest:${match%%:*}: binaryTarget. A binary artifact bypasses Package.resolved, and none is approved (D-9)."
  done < <(grep -n 'binaryTarget' "$manifest" || true)
done < <(git ls-files -z -- ':(icase)Package.swift' ':(icase)*/Package.swift' \
  ':(icase)Package@swift*.swift' ':(icase)*/Package@swift*.swift')

if (( findings > 0 )); then
  echo "$findings dependency finding(s)." >&2
  exit 1
fi
echo "Dependencies match $allowlist."
