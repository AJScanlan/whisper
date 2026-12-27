# ADR-010: Hosted CI and strict compiler settings

- **Status**: Accepted, runner part superseded by ADR-019
- **Date**: 2026-12-16
- **Decision log**: D-32
- **Credence**: 75%

## Context

The M0 gate needs "CI green on every commit" with Swift 6 strict concurrency and zero warnings. NFR-7 asks for Swift 6, complete strict concurrency checking and zero warnings. NFR-8 needs the module dependency rules enforced in CI. The repo is private until the M0 gate (D-29), and Q16 already plans a self-hosted Mac for evals in M1.

## Decision

> **Superseded in part (D-45):** CI runs on a self-hosted Mac pinned to Xcode 27.3, not on the hosted runner pinned to 27.0. See [ADR-019](019-self-hosted-ci-runner.md). The checks and compiler settings below still hold.

`scripts/ci.sh` lints with `swift-format --strict`, then runs SwiftPM's `--explicit-target-dependency-import-check error` on an iOS simulator build, then checks WhisperApp's imports against an allowlist, then builds and tests the `Whisper` scheme through `Whisper.xcworkspace` on an iOS 27.0 simulator. `.github/workflows/ci.yml` runs it on GitHub's hosted `xcode-27` runner with `DEVELOPER_DIR` pinned to Xcode 27.0, the version used locally.

Every target uses Swift 6 language mode, treats warnings as errors and enables `NonisolatedNonsendingByDefault` and `InferIsolatedConformances`. ChatFeature, LibraryFeature, ModelsFeature, SettingsFeature, DesignSystem and WhisperApp default to `MainActor` isolation. Domain, Inference, Storage, ModelDelivery, NetworkEgress and Labs stay nonisolated.

## Alternatives

- **A self-hosted Mac now.** Free and fast, but once the repo is public a fork's pull request could run code on that machine. It waits for M1 evals, which can't run on hosted runners anyway.
- **The runner's default Xcode (27.1).** No pin to maintain, but a laptop on 27.0 and CI on 27.1 can disagree about warnings, which breaks "a green local run predicts a green CI run".
- **`MainActor` by default everywhere.** Fewer annotations, but Domain, Storage and Inference would run on the main thread unless someone remembered to opt out. Generation and encryption must never block the UI (NFR-1, NFR-2).
- **Warnings as errors only in CI.** Friendlier mid-edit, but agents and people would learn to ignore local warnings.

## Consequences

- Concurrency mistakes fail the build everywhere, not just in CI.
- The project needs a workspace: a package added only as a package reference doesn't expose its test targets to the app scheme.
- The `Whisper` scheme builds Labs explicitly, because no production module links it.
- xcodebuild compiles an undeclared import, because every module lands in one products folder. Two checks enforce NFR-8 instead: SwiftPM's import check for package targets, at about 15 seconds a run, and an import allowlist in `ci.sh` for WhisperApp, which SwiftPM can't see.
- SwiftPM checks imports against all dependencies, direct and transitive. A target that gains ModelDelivery as a dependency could import NetworkEgress unnoticed. Today no target depends on ModelDelivery.
- Every Xcode upgrade bumps the pin in `ci.yml` in the same PR.
- While the repo is private, each run spends macOS minutes at 10x. Cancelling superseded runs limits that.

## Revisit if

- Monthly macOS minutes run out before the repo goes public.
- The `xcode-27` image drops Xcode 27.0.
- A real module needs nonisolated UI code often enough that the `MainActor` default costs more than it saves.
