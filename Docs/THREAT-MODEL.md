# Threat model

## Scope and assumptions

v1 has no server to attack, so the realistic threats are other parties on or around the device: platform side channels, backups, keyboards and forensic extraction, then prompt injection once imported content arrives. The method is [STRIDE for security and LINDDUN for privacy](https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks), applied to the data flows in [ARCHITECTURE.md](ARCHITECTURE.md).

Trust assumptions:

- iOS, the Secure Enclave and Apple's frameworks behave as documented. A compromised OS is out of scope.
- Apple's system model runs on device as stated. Its weights are trusted; its output is not.
- Open-model weights are trusted only after hash verification against the curated catalog.
- The user owns the device and is the only principal. The developer is treated as a potential adversary too: the design must make exfiltration impossible, not merely unwanted.

## Assets

Derived data is as sensitive as the conversation it came from; metadata is nearly as sensitive.

| Asset | Sensitivity | Where it lives |
| --- | --- | --- |
| Conversation content: prompts, replies, attachments | Highest | Event log, encrypted per conversation |
| Derived content: summaries, search index, titles | Highest, same as content | Encrypted under the same keys as content, or the master key |
| Metadata: when, how often, how long, which model | High: reveals patterns | Plaintext columns in the store; OS logs if careless |
| Keys: master key and conversation keys | Critical | Master key in the Keychain, this-device-only; conversation keys wrapped in Storage's keyring file (D-43) |
| Model choice and downloads | Medium: hints at interests | Download host; on-device catalog |
| Model weights | High: tampered weights behave like hostile code | App container, verified by hash |

## Adversaries

Nine adversaries, ordered roughly by likelihood for a typical user.

| ID | Adversary | Capability | Main defence |
| --- | --- | --- | --- |
| A1 | Someone holding the unlocked phone | Opens the app and reads history | Optional app lock; privacy cover |
| A2 | Other apps and system surfaces | Pasteboard, Spotlight, notifications, widgets, Handoff, screenshots | SP-3, SP-4 |
| A3 | A third-party keyboard with full access | Logs everything typed | Keyboards blocked by default (SP-5) |
| A4 | Anyone reading an iCloud Backup without Advanced Data Protection, legal process included | Reads app data inside the backup | Store excluded from backups (Q5) |
| A5 | Forensic extraction of a seized phone | Reads whatever files the phone's lock state exposes | Complete file protection, this-device-only keys, per-conversation payload encryption, crypto-shredding |
| A6 | Network observer or model host | Learns that you use Whisper, and which models | Apple-hosted assets; no other traffic |
| A7 | Supply chain | Malicious dependency or tampered model file | Few pinned dependencies, a bill of materials, hash-verified weights |
| A8 | Hostile content (pasted text now, documents in v1.x) | Prompt injection to exfiltrate or mislead | No outbound channel; no remote loads in rendering |
| A9 | The developer, now or under future pressure | Ships an update that exfiltrates | No networking code; open source; egress tests; privacy ledger |

## Threats and mitigations

Each threat names its category and the requirement that answers it. A threat without a requirement is a gap.

| ID | Threat | Category | Mitigation | Requirement |
| --- | --- | --- | --- | --- |
| T1 | History read from an iCloud Backup | LINDDUN data disclosure | Exclude the store from backups | SP-2 |
| T2 | Deleted conversation recovered from free pages or an old export | LINDDUN data disclosure | Crypto-shredding with master-key rotation, plus secure delete | SP-1, ADR-004, ADR-018 |
| T3 | Keyboard extension logs prompts | STRIDE information disclosure | Block extensions by default | SP-5 |
| T4 | App-switcher snapshot shows a sensitive reply | STRIDE information disclosure | Privacy cover when the app resigns active | SP-4 |
| T5 | Content leaks through logs or crash reports | STRIDE information disclosure | Private log interpolation; no content on crash paths | SP-3 |
| T6 | Usage patterns revealed by metadata | LINDDUN detecting, linking | Event kinds and timestamps encrypted (D-43); the rest under complete file protection; no telemetry | SP-1, SP-2, ADR-008 |
| T7 | Rendered Markdown fetches an attacker URL that carries data | STRIDE information disclosure | Native renderer with no remote loads | SP-8 |
| T8 | Injected instructions trigger a tool that leaks data | STRIDE elevation of privilege | No outbound tools; local read-only tools | SP-9 |
| T9 | Tampered model weights | STRIDE tampering | Hash verification against the catalog | SP-7 |
| T10 | A dependency phones home | STRIDE information disclosure | Dependency rule, egress test, bill of materials | SP-6, SP-10, VR-4 |
| T11 | Someone with the unlocked phone reads history | STRIDE spoofing | Optional app lock | SP-13, FR-9 |
| T12 | User does not know what leaves the device (v2 flows) | LINDDUN unawareness | Consent screen showing what, where and why; privacy ledger | SP-11 |
| T13 | A memory kill loses a reply mid-stream | STRIDE denial of service | Incremental commits | NFR-4 |
| T14 | A compromised device injects events into synced history (v2) | STRIDE tampering, repudiation | Per-device signing keys on event envelopes | v2, experiment E2 |

## Residual risks and out of scope

These stay after every mitigation. Say them plainly on the public privacy page.

- **App Store binaries are not reproducible.** Users must trust that the shipped binary matches the source. Egress tests, App Privacy Report evidence and the privacy ledger narrow the gap; they do not close it.
- **Device compromise or an OS exploit**, such as commercial spyware, is out of scope.
- **Coercion** (forcing the user to unlock) is out of scope for v1; there are no duress features.
- **The system model is Apple's.** Whisper cannot audit it; its output may be wrong or refused by guardrails, so it is treated as untrusted.
- **Screen recording and shoulder-surfing** are only partly mitigated by the privacy cover.
- **Apple learns which asset packs a device downloads.** Accepted for v1.
- **Exported files** leave Whisper's protection. Full exports are encrypted by default; single-conversation Markdown exports are plaintext by design.
- **Deleted conversations leave metadata.** Conversation IDs, sequence numbers, row sizes and the list's dates are not encrypted, so they outlive crypto-shredding until the rows are purged (D-8, D-43).
- **A deleted Keychain item may be recoverable.** How completely iOS erases one is unverified, and shredding depends on it for the old master key (ADR-018).
