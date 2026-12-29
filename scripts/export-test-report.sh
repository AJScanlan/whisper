#!/usr/bin/env bash
# Writes the parts of a test run's result bundles that are safe to publish.
#
# Usage: scripts/export-test-report.sh <folder of .xcresult bundles> <output folder>
#
# A result bundle can hold more than test results. When a test exceeds its time
# limit, Xcode adds a spindump, which lists every process on the Mac. So this
# copies only what is named here, and anything new that Xcode adds stays out:
#   summary.json, tests.json  results, durations and failure messages
#   output-<n>.txt            what the test processes printed. summary.json can
#                             leave out a test that timed out; this doesn't.
# Without a bundle, such as after a build failure, it writes nothing. A bundle
# cut off mid-run can't be read: that part is skipped with a warning, so it
# doesn't hide the other bundles.
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "usage: scripts/export-test-report.sh <results folder> <output folder>" >&2
    exit 2
fi
results=$1
report=$2

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

warn() { echo "warning: $1" >&2; }

shopt -s nullglob
for bundle in "$results"/*.xcresult; do
    name=$(basename "$bundle" .xcresult)
    out="$report/$name"
    mkdir -p "$out"
    for part in summary tests; do
        if ! xcrun xcresulttool get test-results "$part" --path "$bundle" > "$out/$part.json"; then
            rm -f "$out/$part.json"
            warn "$name: couldn't read the $part"
        fi
    done
    mkdir -p "$work/$name"
    xcrun xcresulttool export diagnostics --path "$bundle" --output-path "$work/$name" ||
        warn "$name: couldn't export the test output"
    n=0
    while IFS= read -r file; do
        n=$((n + 1))
        cp "$file" "$out/output-$n.txt"
    done < <(find "$work/$name" -type f -name 'StandardOutputAndStandardError*.txt' | sort)
    echo "Exported $name with $n output file(s)."
done
