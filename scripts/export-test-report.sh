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
# Without a bundle, such as after a build failure, it writes nothing.
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "usage: scripts/export-test-report.sh <results folder> <output folder>" >&2
    exit 2
fi
results=$1
report=$2

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

shopt -s nullglob
for bundle in "$results"/*.xcresult; do
    name=$(basename "$bundle" .xcresult)
    out="$report/$name"
    mkdir -p "$out"
    xcrun xcresulttool get test-results summary --path "$bundle" > "$out/summary.json"
    xcrun xcresulttool get test-results tests --path "$bundle" > "$out/tests.json"
    xcrun xcresulttool export diagnostics --path "$bundle" --output-path "$work/$name"
    n=0
    while IFS= read -r file; do
        n=$((n + 1))
        cp "$file" "$out/output-$n.txt"
    done < <(find "$work/$name" -type f -name 'StandardOutputAndStandardError*.txt' | sort)
    echo "Exported $name: summary, tests and $n output file(s)."
done
