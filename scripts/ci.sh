#!/usr/bin/env bash
# The every-change gate: format lint, then build and test the whole graph.
# CI runs this file unchanged, so a green local run predicts a green CI run.
#
# Usage: scripts/ci.sh [fast|simulator]
#   (none)     everything. Run this before a push.
#   fast       every check that needs no simulator: lint, allowlist, imports.
#   simulator  the allowlist, then build and test on the simulator.
# CI runs the two halves as separate jobs, so a runner that can't cope with a
# simulator doesn't hide a lint or import failure (D-44).
#
# Uses xcrun and xcodebuild only, never a bare `swift`: a toolchain manager
# such as swiftly can put an older compiler first on PATH. CI pins Xcode
# through DEVELOPER_DIR (D-32).
#
# Env: CI_DESTINATION overrides the simulator destination.
#      CI_TEST_DIAGNOSTICS=on-failure collects simulator diagnostics when a
#      test fails (default: never).
set -euo pipefail

cd "$(dirname "$0")/.."

stage=${1:-all}
case "$stage" in
    all | fast | simulator) ;;
    *) echo "usage: scripts/ci.sh [fast|simulator]" >&2; exit 2 ;;
esac

destination=${CI_DESTINATION:-"platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0"}
test_diagnostics=${CI_TEST_DIAGNOSTICS:-never}

xcodebuild -version

if [ "$stage" != simulator ]; then
    echo "--- swift-format lint"
    xcrun swift-format lint --strict --recursive --parallel Package.swift Sources Tests WhisperApp
fi

echo "--- dependency allowlist"
# Every resolved package must be on scripts/dependency-allowlist.txt (D-9,
# T10). The self-test runs first, because a broken checker passes everything.
# Both halves run this step before they build: package macros run during a
# build without Xcode's trust prompt, so this check is what decides which
# macro code may run (D-38).
scripts/test-check-dependencies.sh
scripts/check-dependencies.sh

if [ "$stage" != simulator ]; then
    echo "--- module dependency rule"
    # xcodebuild puts every module in one products folder, so an import that
    # Package.swift doesn't declare (ChatFeature importing Storage) still builds
    # there. SwiftPM's import check fails on it (NFR-8). Resolution uses only the
    # committed Package.resolved, so a Package.swift change that the allowlist
    # hasn't seen fails here instead of resolving something new. The triple has
    # no OS version, so each package builds at its own minimum platform, as it
    # does under xcodebuild; Whisper's targets still build at iOS 27 from
    # Package.swift. A versioned triple forces 27.0 on every dependency, and
    # swift-perception 2.0.12 doesn't compile there.
    xcrun swift build \
        --only-use-versions-from-resolved-file \
        --triple arm64-apple-ios-simulator \
        --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
        --explicit-target-dependency-import-check error \
        --scratch-path .build/spm

    echo "--- Domain's LedgerKit import"
    # Domain may import LedgerKit only as `internal import`, so the compiler
    # rejects any public Domain declaration that names a LedgerKit type and no
    # LedgerKit type reaches a Feature module (D-36). Any other import form fails.
    if grep -rnE '^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*([a-z]+[[:space:]]+)?import[[:space:]]+((typealias|struct|class|enum|protocol|let|var|func)[[:space:]]+)?LedgerKit([[:space:].]|$)' \
        --include='*.swift' Sources/Domain |
        grep -vE ':[0-9]+:internal import LedgerKit[[:space:]]*$'; then
        echo "error: Domain must import LedgerKit as 'internal import LedgerKit' (D-36)" >&2
        exit 1
    fi

    echo "--- app imports"
    # WhisperApp is an Xcode target, so the SwiftPM check above can't see it, and
    # xcodebuild links anything a product pulls in transitively. ARCHITECTURE.md
    # allows the app the Feature modules, plus Domain, Storage and Inference for
    # wiring the composition root only (D-37).
    allowed_app_imports="SwiftUI ChatFeature LibraryFeature ModelsFeature SettingsFeature Domain Storage Inference"
    forbidden=0
    while IFS=: read -r file line module; do
        case " $allowed_app_imports " in
            *" $module "*) ;;
            *) echo "error: $file:$line imports $module; WhisperApp may import only: $allowed_app_imports" >&2
               forbidden=1 ;;
        esac
    done < <(grep -rnE '^[[:space:]]*(@[A-Za-z]+[[:space:]]+)*import[[:space:]]' --include='*.swift' WhisperApp |
        sed -E 's/^([^:]+):([0-9]+):[[:space:]]*(@[A-Za-z]+[[:space:]]+)*import[[:space:]]+((typealias|struct|class|enum|protocol|let|var|func)[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*).*/\1:\2:\6/')
    [ "$forbidden" -eq 0 ]
fi

if [ "$stage" = fast ]; then
    exit 0
fi

echo "--- build and test"
# The workspace, not the project: only a workspace member package exposes
# its test targets to the app scheme. The scheme also builds Labs, which no
# production module links. Package macros run without Xcode's trust prompt,
# which a headless build can't answer: the allowlist and the revisions pinned
# in Package.resolved are what decide which macro code runs (D-38). So
# xcodebuild may only build those revisions: it resolves from the root
# Package.resolved and fails, rather than resolving afresh, if that file
# can't satisfy Package.swift. On a failing test, xcodebuild's default
# collects diagnostics from the simulator, which on a local simulator can
# hang until it times out after 600 s; the failures are already in the
# result bundle, so the gate skips that step.
xcodebuild \
    -skipMacroValidation \
    -onlyUsePackageVersionsFromResolvedFile \
    -disableAutomaticPackageResolution \
    -workspace Whisper.xcworkspace \
    -scheme Whisper \
    -destination "$destination" \
    -derivedDataPath .build/xcode \
    -quiet \
    -collect-test-diagnostics "$test_diagnostics" \
    CODE_SIGNING_ALLOWED=NO \
    test
