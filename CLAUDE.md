# CLAUDE.md

Whisper is an iPhone chat app for on-device models in which the user is the only party who can read a conversation. It is a learning project built like a production app. It is in M0: the app chats with the system model through LedgerKit, and most modules are still placeholder targets.

## Where things are

- `Docs/` is the single source of truth for why and what (D-31). Start at [Docs/README.md](Docs/README.md).
- Read the relevant doc before you design anything:
  - Module boundaries: [Docs/ARCHITECTURE.md](Docs/ARCHITECTURE.md)
  - Requirement IDs (FR, NFR, SP, VR): [Docs/REQUIREMENTS.md](Docs/REQUIREMENTS.md)
  - Threats (A, T): [Docs/THREAT-MODEL.md](Docs/THREAT-MODEL.md)
  - Current milestone and its gate: [Docs/ROADMAP.md](Docs/ROADMAP.md)
- [Docs/DECISIONS.md](Docs/DECISIONS.md) wins any conflict. If another doc disagrees with it, that doc is stale, so fix it in the same PR.
- A change that settles a design choice adds a D-id row to DECISIONS.md. If there were real alternatives, it also adds an ADR in [Docs/ADR/](Docs/ADR/README.md). Never renumber or reuse an ID. The `/decision` skill does this and checks the ledger.
- LedgerKit, the event-log engine, lives in its own repo (AJScanlan/LedgerKit). Its `Documentation/SPEC.md` is binding for anything that touches the log.

## Build and test

- `scripts/ci.sh` is the every-change gate: `swift-format lint --strict`, then a dependency check that fails on any resolved package missing from `scripts/dependency-allowlist.txt`, then an import check that fails on any undeclared module dependency and an allowlist of WhisperApp's imports, then build and test through `Whisper.xcworkspace` on an iOS 27.0 simulator. CI runs the same script (D-32).
- Use `xcrun swift-format` and `xcodebuild`, never a bare `swift`: a swiftly toolchain earlier on PATH is older than Xcode's.
- Warnings are errors in every target. UI modules (Features, DesignSystem, app) default to `MainActor`; the rest are nonisolated.
- Open `Whisper.xcworkspace`, not the project. Only the workspace runs the package's tests.

## Rules that are not negotiable

These are the product's claims. See the Principles section of [Docs/CHARTER.md](Docs/CHARTER.md#principles).

- No networking outside the NetworkEgress module.
- No new dependency without an ADR.
- No telemetry.
- No conversation content in logs, which means `Logger` with private interpolation.
- Do not weaken or delete a test to make a change pass. Say so and stop instead.

## Commits and pull requests

- Write every commit header and PR title as a Conventional Commits header: `<type>[(scope)][!]: <description>`. Types, scopes and examples are in [CONTRIBUTING.md](CONTRIBUTING.md#commits).
- Check a header with `scripts/check-commit-msg.sh "<header>"` before committing. Don't bypass the hook with `--no-verify`.
- Cite IDs in footers, for example `Refs: D-26, SP-1`.
- When you open a PR, fill in `.github/pull_request_template.md` section by section. Answer every Privacy line, and delete only the sections that don't apply.
- PRs merge by squash, so the PR title is the commit that lands on `main`.
