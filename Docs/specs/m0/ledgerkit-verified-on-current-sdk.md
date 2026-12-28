# LedgerKit is green on Xcode 27.3, locally and in CI

- **Milestone**: M0, gate item it moves: "LedgerKit 0.2 tagged with encrypted payloads and a compaction event, with its own tests green" (the "verified against the current SDK" deliverable)
- **Status**: Done
- **Refs**: D-27, D-45; LedgerKit SPEC §7.1, N11; M9-PLAN D72

## Behaviour

The work is in AJScanlan/LedgerKit.

- LedgerKit's suite passes on the 27.3 SDK. Today it fails two tests: the SDK moved, and `Transcript.Entry` gained a `data` case in 27.2.
- LedgerKit ignores `data` entries, and SPEC.md and a test both say so.
- Every pull request runs CI again, on the newest Xcode the runner has. GitHub disabled the workflow for inactivity after 7 December 2026, so six PRs merged with no checks. It was re-enabled on 27 December. The last run chose Xcode 27.0 because of D72's open defect.

## Acceptance checks

- [x] `DriverPipelineTests/dataEntriesAreIgnored`: a `data` entry in a response produces no tool record and leaves the reply's text unchanged. It runs on the iOS 27.3 simulator, and on 27.2 in CI. It reports skipped on systems older than 27.2.
- [x] `AppleErrorSurfaceTests/consumedDeclarationsAreStable`: passes with `data` in the `Transcript.Entry` manifest, beside a comment that cites the SPEC amendment.
- [x] `AppleErrorSurfaceTests/sdkBuildIsPinned`: passes against `26C57`. This line changes last, after the steps in LedgerKit's TOOLCHAIN.md, "When the SDK moves".
- [x] `xcrun swift test` exits 0, and so does `LEDGERKIT_DEVICE=1 xcrun swift test`, with only the Private Cloud Compute, `LEDGERKIT_DEEP` and `LEDGERKIT_RECORD` tests skipped, plus `dataEntriesAreIgnored` on a Mac older than macOS 27.2.
- [x] `xcodebuild test` on the LedgerKit scheme exits 0 on an iOS 27.0 and an iOS 27.3 simulator.
- [x] `gh workflow list -R AJScanlan/LedgerKit` shows `CI` as active, and both of its jobs pass on this slice's pull request.
- [x] That run's log prints `build 26C57`, on a runner image that also holds Xcode 27.0. This proves the D72 fix.

## Out of scope

- Recording or replaying `data` entries, and any other new 27.x API.
- Sealed stores ([seal-content-at-rest](seal-content-at-rest.md)), which build on this.
- Moving LedgerKit's CI to the self-hosted Mac, required checks on its `main`, and D72's app-build and device steps.

## Modules and privacy

- **Touches**: LedgerKit's tests, CI workflow and scripts, `SPEC.md` and `TOOLCHAIN.md`. No library source, and no Whisper module.
- **Privacy**: none.

## Eval impact

None.

## Open questions

None. Alexander chose on 2026-12-27 to ignore `data` entries, by amending LedgerKit SPEC N11 and §7.1. AJScanlan/LedgerKit#8 says when to revisit that.
