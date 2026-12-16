# CI is green on a Swift 6 skeleton

- **Milestone**: M0, gate item it moves: "CI green on every commit" (deliverable: "CI with Swift 6 strict concurrency and zero warnings")
- **Status**: Ready
- **Refs**: NFR-7, NFR-8, D-10, D-30, D-32, ADR-010

## Behaviour

- `Package.swift` at the repo root has one target per module in the ARCHITECTURE.md table. Each depends only on what its "may depend on" column allows, so a forbidden module dependency fails the build.
- `Whisper.xcworkspace` holds the package and `Whisper.xcodeproj`, whose one `WhisperApp` target (bundle ID `dev.ajscanlan.whisper`, iOS 27) launches to a placeholder screen.
- Every target compiles in Swift 6 language mode with warnings as errors. Features, DesignSystem and the app are `MainActor` by default; Domain, Inference, Storage, ModelDelivery, NetworkEgress and Labs stay nonisolated. `NonisolatedNonsendingByDefault` and `InferIsolatedConformances` are on.
- `scripts/ci.sh` lints, checks that every import is a declared dependency, builds and tests. The `CI` workflow runs it on the hosted `xcode-27` runner, pinned to Xcode 27.0, on every pull request and push to `main`.

## Acceptance checks

- [x] `DomainTests/skeletonLinks`: a Swift Testing test that imports Domain passes.
- [x] `scripts/ci.sh` exits 0 locally: `swift-format lint --strict`, the import check, `xcodebuild build` and `xcodebuild test` on an iOS 27.0 simulator all pass with warnings as errors.
- [x] Adding a warning (an unused `let`) to Storage or to WhisperApp makes `scripts/ci.sh` exit non-zero. Checked once by hand, then reverted.
- [x] Adding `import Storage` to ChatFeature, or `import NetworkEgress` to WhisperApp, makes `scripts/ci.sh` exit non-zero. Checked once by hand, then reverted.
- [x] `scripts/check-privacy.sh` exits 0 over the new Swift files.
- [ ] The `CI` workflow is green on this PR.

## Out of scope

The networking-import check is VR-5 in `scripts/check-privacy.sh`, already in CI. Also out of scope: the `Package.resolved` allowlist, the agent stop hook, TCA, LedgerKit and `ScriptedLanguageModel`.

## Modules and privacy

- **Touches**: every module as an empty placeholder, plus WhisperApp. Within the ARCHITECTURE.md dependency rules.
- **Privacy**: none. No networking, logging, storage or entitlements. No dependencies are added.

## Eval impact

None.

## Open questions

None. The runner, Xcode pin and isolation defaults are D-32.
