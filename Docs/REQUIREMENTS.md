# Requirements

## How to read this file

Every requirement has an ID so tests, ADRs and commits can cite it. Priority is MoSCoW for v1: Must rows define the v1 cut; everything else can slip without a re-plan. Each row traces to a goal, principle or threat in the other docs in this folder.

## Functional requirements (v1)

| ID | Requirement | Priority | Notes |
| --- | --- | --- | --- |
| FR-1 | Multi-turn chat with streamed tokens, stop and regenerate | Must | Partial output is persisted as it streams |
| FR-2 | Model picker across the system model and one curated open model (D-20) | Must | Shows each availability state: Apple Intelligence off, device not eligible, model downloading |
| FR-3 | Model install with size disclosed and consent first; delete models; show storage use | Must | [App Review 4.2.3](https://developer.apple.com/app-store/review/guidelines/#minimum-functionality) requires disclosure before first-launch downloads |
| FR-4 | Conversation list, local full-text search, rename, delete | Must | The search index stays local and encrypted |
| FR-5 | Export one conversation (Markdown, JSON) or everything (encrypted archive) | Must | Export is the user's backup if backups are excluded (Q5) |
| FR-6 | Context meter with automatic compaction near the limit | Must | Uses `contextSize` and `tokenCount(for:)` |
| FR-7 | Per-message provenance: model, OS version, settings, token usage, timing | Must | Feeds honesty in the UI and the evals |
| FR-8 | Edit an earlier message and branch the conversation | Should | Cheap with event sourcing: a branch is a projection |
| FR-9 | Optional app lock with Face ID and a privacy cover in the app switcher | Should | Threat A1 |
| FR-10 | Image input with the system model | Could | Supported by the iOS 27 system model; stretch goal, cut first (D-22) |
| FR-11 | Retention setting: auto-delete conversations older than N days | Could | Crypto-shredding makes this cheap |
| FR-12 | Voice input through on-device speech recognition | Could | v1.x unless Q9 says otherwise |
| FR-13 | Document import and question answering | Won't | Untrusted content; needs the prompt-injection work first |

## Non-functional requirements

Budgets marked "set in M1" are measured on real devices before they become pass/fail gates.

| ID | Requirement | Priority | Notes |
| --- | --- | --- | --- |
| NFR-1 | Time to first token and tokens per second within budget on the oldest supported iPhone | Must | Set in M1 |
| NFR-2 | Check available memory before loading a model; unload on memory warnings; work without the increased-memory entitlement | Must | Per-app ceiling measured near 6 GB even on 12 GB iPhones |
| NFR-3 | Adapt to thermal state and Low Power Mode: smaller model, shorter output or pause | Should | A designed state, per principle 9 |
| NFR-4 | A force-quit mid-generation loses nothing before the last committed chunk | Must | The event log commits incrementally |
| NFR-5 | Cold launch to interactive under 1 s, excluding model load | Should | Placeholder; set in M1 |
| NFR-6 | VoiceOver reads streamed replies sensibly; largest Dynamic Type sizes; Reduce Motion respected | Must | Streaming with VoiceOver is a hard case; prototype it in M2 |
| NFR-7 | Swift 6 language mode, complete strict concurrency checking, zero warnings | Must | Learning goal L5 |
| NFR-8 | Modular Swift packages with dependency rules enforced in CI | Must | The egress guarantee depends on it |
| NFR-9 | English first, every string localisable | Should |  |

## Security and privacy requirements

[OWASP MASVS v2.1](https://github.com/OWASP/owasp-masvs/releases) has 24 controls in eight groups. Whisper targets STORAGE, CRYPTO, PLATFORM, CODE and PRIVACY fully, AUTH partly, NETWORK minimally and RESILIENCE not at all.

| ID | Requirement | MASVS | Priority |
| --- | --- | --- | --- |
| SP-1 | Encrypt event records, snapshots and titles with a per-conversation key (AES-GCM, CryptoKit); wrap those keys with a master key held in the Keychain, this-device-only, when-unlocked; rotate the master key when a conversation is deleted (D-43) | STORAGE-1, CRYPTO-1, CRYPTO-2 | Must |
| SP-2 | Use complete file protection wherever background work allows; exclude the store from backups | STORAGE-1 | Must |
| SP-3 | No conversation content in logs, crash reports, notifications, Spotlight, Handoff or widgets; redact logs by default | STORAGE-2, PRIVACY-1 | Must |
| SP-4 | Privacy cover in the app switcher; pasteboard writes are local-only and expire | PLATFORM-3, STORAGE-2 | Must |
| SP-5 | Block third-party keyboards by default with a visible opt-out ([MASWE-0061](https://mas.owasp.org/MASWE/MASVS-PLATFORM/MASWE-0061)) | PLATFORM-3 | Should |
| SP-6 | All networking lives in one module; App Transport Security on; model download is the only allowed traffic | NETWORK-1 | Must |
| SP-7 | Verify model files against pinned hashes before loading; treat weights as code | CODE-3, CODE-4 | Must |
| SP-8 | Render model output as native attributed text; never load remote images or follow links automatically (blocks [Markdown exfiltration](https://simonwillison.net/tags/exfiltration-attacks)) | PLATFORM-2, CODE-4 | Must |
| SP-9 | No tool combines private data, untrusted content and an outbound channel; v1 tools are local and read-only | CODE-4 | Must |
| SP-10 | Dependencies pinned, licence-checked and listed in a CycloneDX bill of materials per release | CODE-3 | Must |
| SP-11 | Privacy manifest accurate; App Store label "Data Not Collected"; an in-app page lists every data flow | PRIVACY-1, PRIVACY-3 | Must |
| SP-12 | Export and delete everything from Settings, including crypto-erasure of all keys | PRIVACY-4 | Must |
| SP-13 | App lock uses LocalAuthentication bound to a Keychain item, not a stored boolean | AUTH-2 | Should |
| SP-14 | Minimum OS enforced at iOS 27 | CODE-1 | Should |
| SP-15 | Jailbreak and tamper detection; the rationale is recorded in an ADR | RESILIENCE-1 to 4 | Won't |

## Verification requirements

The deterministic core is proven by tests and specs; the probabilistic edge is measured by evaluations. Neither substitutes for the other.

| ID | Requirement | How | Priority |
| --- | --- | --- | --- |
| VR-1 | Every user flow runs in tests against a scripted model (LedgerKit's `ScriptedLanguageModel`) | Swift Testing, fully deterministic | Must |
| VR-2 | Eval suites per core task: summarisation fidelity (used by compaction), instruction following, refusal behaviour, tool-call correctness; baselines stored per model and OS | Evaluations framework, rerun on every OS beta and model change | Must |
| VR-3 | The conversation state machine has a TLA+ spec, model-checked in CI | TLC on every change to the spec | Should |
| VR-4 | Privacy tests: zero egress outside the network module, backup exclusion, log redaction, snapshot cover | Unit tests plus a UI test run behind a recording proxy | Must |
| VR-5 | Only the network module may import networking APIs | Static dependency check in CI | Must |
| VR-6 | Track peak memory, time to first token and tokens per second on real devices | XCTest metrics and the Foundation Models instrument | Should |
| VR-7 | Replaying any event log yields the same projection state | Property-based tests over generated event sequences | Should |
