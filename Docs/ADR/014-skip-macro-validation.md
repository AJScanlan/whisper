# ADR-014: CI runs package macros, trusting pinned revisions

- **Status**: Accepted
- **Date**: 2026-12-20
- **Decision log**: D-38
- **Credence**: 80%

## Context

TCA (D-17) brings Swift macros from five packages: ComposableArchitecture, CasePaths, Dependencies, Perception and SwiftNavigation. A macro runs code inside the compiler at build time, so Xcode refuses to run a package's macros until someone trusts them, and records a fingerprint per macro in `~/Library/org.swift.swiftpm/security/`. A headless `xcodebuild` has no one to ask, so `scripts/ci.sh` fails before any test runs.

D-32 makes `scripts/ci.sh` the one gate, run the same way on a Mac and on GitHub's hosted runner. Build-time code is part of the supply-chain surface (A7, T10), which D-9 and SP-10 already guard: `scripts/check-dependencies.sh` fails on any resolved package that isn't on `scripts/dependency-allowlist.txt`, and `Package.resolved` pins each package to an exact revision.

## Decision

`scripts/ci.sh` passes `-skipMacroValidation` to `xcodebuild`. Trust in macro code comes from the allowlist, which decides which packages may resolve, and from the pinned revisions in `Package.resolved`, which decide which code they contain.

The same call passes `-onlyUsePackageVersionsFromResolvedFile` and `-disableAutomaticPackageResolution`, so `xcodebuild` builds exactly the root file's revisions, or fails. Without them, a fresh checkout could resolve a newer release that `Package.swift`'s `from:` range allows, and that release's macros would run without anyone reviewing a pin.

## Alternatives

- **Trust each macro in Xcode, per machine.** It keeps Xcode's fingerprint check. Rejected because it works only on the Mac that clicked Trust: the hosted runner still fails, so CI and local runs would differ (D-32), and every TCA bump asks again.
- **Turn off validation for all of Xcode with `defaults write com.apple.dt.Xcode IDESkipMacroFingerprintValidation`.** One command, and CI could do it too. Rejected because it reaches every project on the Mac, not just this one, and it lives outside the repo, where review can't see it.

## Consequences

Local runs and CI behave the same way, and a TCA bump needs no manual step. The cost is the fingerprint check itself: Xcode no longer notices when a macro's code changes. A bump changes the pinned revision in `Package.resolved`, and `guard-files.sh` asks before that file is edited, so a reviewed pin bump is the only gate on new macro code. Opening the workspace in Xcode's UI still asks for trust; that prompt is per user and doesn't affect CI.

## Revisit if

SwiftPM or Xcode offers a committed, per-repo trust list for macros, such as a fingerprint file CI can read. Or a macro package wants a version that resolves to a revision nobody reviews, such as a branch pin.
