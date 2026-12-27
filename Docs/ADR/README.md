# Architecture decision records

One file per decision that has real alternatives and lasting consequences. Every ADR cites its D-id in [DECISIONS.md](../DECISIONS.md); smaller decisions live only there.

| ADR | Title | Status |
| --- | --- | --- |
| [001](001-inference-abstraction.md) | Inference through Foundation Models `LanguageModel` | Accepted (D-11) |
| [002](002-state-model.md) | Event sourcing through LedgerKit | Proposed |
| [003](003-persistence.md) | CryptoKit payload encryption in LedgerKit's store | Accepted (D-26) |
| [004](004-deletion.md) | Deletion by crypto-shredding | Accepted (D-8) |
| [005](005-ui-architecture.md) | The Composable Architecture | Accepted (D-17) |
| [006](006-model-delivery.md) | Model delivery through Background Assets | Accepted (D-21), gated by the M1 spike |
| [007](007-output-rendering.md) | Native Markdown rendering with no remote loads | Proposed |
| [008](008-telemetry.md) | No telemetry | Accepted (D-9) |
| [009](009-minimum-os.md) | Minimum OS iOS 27 | Accepted (D-10, D-16) |
| [010](010-ci-and-compiler-settings.md) | Hosted CI and strict compiler settings | Accepted (D-32), runner part superseded by ADR-019 |
| [011](011-sync-envelope-timing.md) | v2 sync envelope fields wait for LedgerKit's sync design | Accepted (D-34) |
| [012](012-feature-domain-boundary.md) | Features own their TCA clients; Domain owns the snapshots | Accepted (D-35, D-36) |
| [013](013-domain-live-configuration.md) | The app configures Domain with a store location and a model | Accepted (D-37) |
| [014](014-skip-macro-validation.md) | CI runs package macros, trusting pinned revisions | Accepted (D-38) |
| [015](015-session-retro.md) | A retro after each session, promoting findings on repeat | Accepted (D-39) |
| [016](016-agent-privacy-scan-covers-bash.md) | The agent privacy scan covers Bash | Accepted (D-40) |
| [017](017-store-file-protection.md) | The conversation store uses complete file protection | Accepted (D-42) |
| [018](018-conversation-key-lifecycle.md) | Conversation keys are wrapped, and deleting one rotates the master key | Accepted (D-43) |
| [019](019-self-hosted-ci-runner.md) | CI runs on a self-hosted Mac, for trusted jobs only | Accepted (D-45) |

## Writing one

- Copy [TEMPLATE.md](TEMPLATE.md) to `NNN-short-title.md`, using the next number. Numbers are never reused.
- Status is **Proposed**, **Accepted**, or **Superseded by ADR-NNN**. Don't edit an Accepted ADR's decision; write a new one that supersedes it and update both headers.
- Keep it to a page. State the credence, the alternative you rejected and why, and what would make you revisit it.
- An ADR lands in the same PR as the D-id row and, where there is one, the code.
