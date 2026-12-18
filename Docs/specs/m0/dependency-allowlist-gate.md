# An unapproved package fails CI

- **Milestone**: M0, gate item it moves: "CI green on every commit". It guards the next deliverable, "TCA + LedgerKit skeleton", which brings in TCA's transitive packages (#13).
- **Status**: Ready
- **Refs**: SP-6, SP-10, T10, D-9, D-32, D-14, D-26, #17

## Behaviour

- `scripts/dependency-allowlist.txt` lists every package Whisper may resolve, one per line, as `<identity> <location> <ref>`. The ref is the D-id or ADR that approved the package (D-9). Lines starting with `#` are comments. It starts with `grdb.swift` (D-26) and `ledgerkit` (D-14).
- `scripts/check-dependencies.sh` reads every committed `Package.resolved` in the repo. The set of `identity` and `location` pairs it finds must equal the allowlist exactly. An unlisted pin fails. So does a listed identity at a different location (a fork swap), and so does a listed package that nothing resolves (a stale entry). A `Package.resolved` that isn't version 2 or 3 with a `pins` array fails closed. The script also fails in three more cases, because packages reach the app only through the root `Package.swift`: `project.pbxproj` declares an `XCRemoteSwiftPackageReference`, any manifest is tracked besides the root `Package.swift` (a nested one, a version-specific `Package@swift-*.swift`, or a case variant), or a manifest mentions `binaryTarget`, whose artifact never appears in `Package.resolved`.
- Version bumps of an allowed package pass, since a bump is a `deps` change and needs no ADR.
- `scripts/ci.sh` runs the self-test and then the check before it builds. Its `swift build` step adds `--only-use-versions-from-resolved-file`, so if `Package.swift` changes without its `Package.resolved`, resolution fails instead of quietly resolving something new.
- `guard-files.sh` asks before an agent edits the allowlist, as it already does for `Package.resolved`, and before an edit adds a `binaryTarget` to any manifest form.

## Acceptance checks

- [x] `scripts/test-check-dependencies.sh` exits 0. In a throwaway repo it asserts that the checker passes on the current two pins with a version bump, and that it fails in each of these cases: an unlisted identity; `ledgerkit` at another location; an allowlisted package that no file resolves; an unlisted pin in a second committed `Package.resolved` (such as `Whisper.xcworkspace/xcshareddata/swiftpm/`); a `project.pbxproj` containing `XCRemoteSwiftPackageReference`; a version 1 `Package.resolved`; a `Package.resolved` that isn't JSON; a nested `Tools/Package.swift`; a `binaryTarget` in the root manifest; a root `Package@swift-6.2.swift`; a nested `Tools/package.swift`.
- [x] `scripts/check-dependencies.sh` exits 0 on this branch.
- [x] Adding `swift-collections` to `Package.swift` and running `scripts/ci.sh` exits non-zero in two ways. First, without committing the updated `Package.resolved`, it fails at resolution. Second, with `Package.resolved` updated, it fails at the allowlist step. Checked once by hand, then reverted, and the PR's Testing section records both outputs.
- [ ] `scripts/ci.sh` exits 0, and the `CI` workflow is green on this PR.
- [x] `grep -n dependency-allowlist .claude/hooks/guard-files.sh` prints a match.
- [x] The `jq` check in `Docs/specs/m0/replay-scripted-message.md` points to `scripts/check-dependencies.sh`. PROCESS.md's Gates row for the dependency allowlist is no longer "Planned", and CONTRIBUTING.md's `scripts/ci.sh` paragraph names the step.
- [x] `scripts/check-privacy.sh` and `.claude/skills/decision/scripts/ledger.sh check` exit 0.

## Out of scope

The CycloneDX bill of materials and licence check (SP-10), apart from the allowlist. Checking that each allowlist ref exists in DECISIONS.md. Pinning the transitive revisions themselves, which `Package.resolved` already does. Adding TCA, which is #13.

## Modules and privacy

- **Touches**: no Swift module. Changes `scripts/`, `.claude/hooks/guard-files.sh` and docs.
- **Privacy**: dependencies, yes. This slice is the gate for T10. The checks above prove that an unapproved package cannot reach `main`. No change to egress, storage, logging or keys.

## Eval impact

None.

## Open questions

None.
