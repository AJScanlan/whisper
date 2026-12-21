# Architecture

## Shape of the system

Whisper is a set of Swift packages around one append-only event log. Screens render projections of LedgerKit events; inference runs through Foundation Models' `LanguageModelSession` whatever the backend; exactly one module may touch the network. Every dependency below is compile-time and enforced in CI.

## At a glance

Module dependencies: one event log at the core, one egress point. Solid arrows are compile-time dependencies; dotted arrows go through a witness, so tests swap in a scripted fake.

```mermaid
flowchart TD
    App[WhisperApp<br/>composition root]
    Features[Features<br/>Chat · Library · Models · Settings]
    DS[DesignSystem]
    Domain[Domain<br/>commands · projections · budgeter]
    Inference[Inference<br/>LanguageModelSession]
    MD[ModelDelivery<br/>catalog · hashes · Background Assets]
    Storage[Storage<br/>keys · encryption · shredding]
    LK[(LedgerKit<br/>event log, own repo)]
    NE[NetworkEgress<br/>the only networking code]
    Net((network))

    App --> Features
    App -. wires .-> Storage
    App -. wires .-> Domain
    App -. wires .-> Inference
    Features --> Domain
    Features --> DS
    Domain --> LK
    Domain -. witness .-> Inference
    Domain -. witness .-> MD
    Storage --> LK
    MD --> NE
    NE --> Net
```

Features see only Domain; Domain reaches inference and the model catalog through witnesses, so those can be swapped for a scripted fake in tests. The event log is a direct dependency on LedgerKit. Two targets sit outside the picture: EvalSuite (test-only) and Labs (flagged spikes that no production module may import).

## Modules and dependency rules

The "must not depend on" column is the point: it is what makes the privacy and testability claims structural rather than promised.

| Module | Responsibility | May depend on | Must not depend on |
| --- | --- | --- | --- |
| WhisperApp | Composition root, scenes, lifecycle; builds Domain from Storage's store location and Inference's model (D-37) | Feature modules; Domain, Storage and Inference for wiring only | — |
| Features (Chat, Library, Models, Settings) | TCA reducers and views; view state as enums | Domain, DesignSystem | Storage, Inference, ModelDelivery, NetworkEgress |
| Domain | Commands to events, projections, context budgeting, provenance | LedgerKit, and Inference and ModelDelivery through witnesses | UI frameworks, NetworkEgress |
| Inference | `LanguageModelSession` over every backend; backend registry; measurement hooks | FoundationModels, Core AI, MLX Swift LM | Storage, NetworkEgress |
| LedgerKit (own repo) | Event log, projections, schema evolution, replay | A storage protocol | Anything Whisper-specific |
| Storage | Store location, encrypted store, key hierarchy, crypto-shredding, backup exclusion | CryptoKit, Security, LedgerKit’s encryption hook (ADR-003) | NetworkEgress |
| ModelDelivery | Curated catalog, licence metadata, Background Assets, hash checks | BackgroundAssets, CryptoKit, NetworkEgress | Domain, Storage |
| NetworkEgress | The only networking code; allowlist; records every request for the privacy page | Foundation networking | Everything else |
| DesignSystem | Components, tokens, accessibility helpers, Markdown renderer with remote loading disabled | SwiftUI | Domain |
| EvalSuite (test target) | Evaluation suites, datasets, baselines | Inference, Domain | Shipping targets |
| Labs | Spikes behind flags | Anything | Imported by any production module |

If Apple-hosted Background Assets prove reliable, NetworkEgress ships empty: the system downloads models, and the app links no networking code. Credence 60%.

## Key decisions

Each row has an ADR in [`ADR/`](ADR/README.md); rows backed by a decided D-id are Accepted, the rest Proposed. Credence is my probability that the recommendation survives v1.

| ADR | Decision | Recommendation | Credence | Main alternative and why not |
| --- | --- | --- | --- | --- |
| [001](ADR/001-inference-abstraction.md) | Inference abstraction | Foundation Models `LanguageModel` and `LanguageModelSession` for every backend | 90% | A custom protocol over llama.cpp or MLX: redundant since WWDC26 |
| [002](ADR/002-state-model.md) | State model | Event sourcing through LedgerKit; projections for the UI and for session transcripts | 80% | SwiftData models as the source of truth: simpler, but loses provenance, branching and sync-readiness |
| [003](ADR/003-persistence.md) | Persistence | LedgerKit’s SQLite store (GRDB) with CryptoKit AES-GCM payload encryption under per-conversation keys, complete file protection and secure delete; no SQLCipher (D-26) | 60% | SQLCipher whole-database encryption: hides envelope metadata too, but needs a forked GRDB manifest and does not shred per conversation. The search index must hold ciphertext or live under the same keys |
| [004](ADR/004-deletion.md) | Deletion | Crypto-shredding: destroy the conversation key, delete its derived rows (search index, title, summaries) with secure\_delete on, then compact (D-8) | 75% | Tombstones plus compaction alone leave recoverable plaintext until compaction runs |
| [005](ADR/005-ui-architecture.md) | UI architecture | The Composable Architecture (decided, D-17); reducers hold UI state only | Decided | Plain SwiftUI with Observation: less ceremony, but no exhaustive TestStore |
| [006](ADR/006-model-delivery.md) | Model delivery | Apple-hosted Background Assets for the one curated model, gated by an M1 spike; Hugging Face as disclosed fallback (D-21) | 65% | Hugging Face downloads leak IP address and model choice to a third party; an own CDN means running a server |
| [007](ADR/007-output-rendering.md) | Output rendering | Native `AttributedString` Markdown; no web views; no remote loads | 85% | A web-view renderer: richer, but a script and exfiltration surface |
| [008](ADR/008-telemetry.md) | Telemetry | None; MetricKit stays on device; diagnostics export only on request | 85% | Opt-in privacy-preserving analytics |
| [009](ADR/009-minimum-os.md) | Minimum OS | iOS 27 | 85% | iOS 26 with a custom abstraction for open models |
| [010](ADR/010-ci-and-compiler-settings.md) | CI and compiler settings | GitHub's hosted `xcode-27` runner pinned to Xcode 27.0; Swift 6 with warnings as errors; `MainActor` by default in UI modules only (D-32) | 75% | A self-hosted Mac now: free and fast, but once the repo is public a fork's pull request could run code on it |
| [011](ADR/011-sync-envelope-timing.md) | Sync envelope timing | Device ID, per-device sequence and HLC timestamp wait for LedgerKit's v0.3 sync design; logs keep one writer so a store migration backfills them exactly (D-34) | 75% | All three in LedgerKit 0.2: no migration, but shapes fixed before a sync design, and a stable device ID that outlives deletion |
| [012](ADR/012-feature-domain-boundary.md) | Feature and Domain boundary | Each feature declares its TCA client over a plain async Domain API; Domain yields its own `Sendable` snapshots, never LedgerKit types (D-35, D-36) | 80% | One client in Domain over swift-dependencies, re-exporting LedgerKit's `Conversation`: less code, but Domain gains Point-Free packages and reducers hold LedgerKit types |
| [013](ADR/013-domain-live-configuration.md) | Domain's live configuration | A Domain-owned configuration: store location from Storage, `any LanguageModel` from Inference, a Domain-owned model identity; WhisperApp wires them (D-37) | 75% | A public LedgerKit import in Domain: less code, but every feature would see LedgerKit |
| [014](ADR/014-skip-macro-validation.md) | Package macros in CI | `xcodebuild -skipMacroValidation`; the dependency allowlist and the revisions pinned in `Package.resolved` decide which macro code runs (D-38) | 80% | Trusting each macro in Xcode: keeps the fingerprint check, but only on one Mac, so hosted CI fails |
| [016](ADR/016-agent-privacy-scan-covers-bash.md) | Agent privacy scan | `scripts/check-privacy.sh` as a hook after every Edit, Write and Bash call; after Bash it scans every Swift file the branch changes (D-40) | 80% | A pre-commit git hook: also covers hand edits, but runs only at commit time, and the user decides when to commit |

ADR-003 depends on the encryption hook added in LedgerKit 0.2 during M0 (D-27). [GRDB 7.10 added SQLCipher support through Swift Package Manager](https://forums.swift.org/t/grdb-v7-10-0-android-linux-windows-and-sqlcipher-swiftpm/84754), though it still needs a forked manifest.

**TCA and LedgerKit boundary.** LedgerKit is the only source of truth for conversation history. Domain maps LedgerKit's projection to its own `Sendable` snapshot types, such as `ConversationSnapshot`, and yields them as an `AsyncStream`, so no LedgerKit type reaches a Feature module (D-36). Each feature reads those snapshots and sends commands through its own TCA dependency client, such as ChatFeature's `ChatClient`, whose live value wraps the plain async Domain API; Domain depends on no TCA package (D-35). Reducer state mirrors only what the screen shows. TCA's exhaustive `TestStore` then pins down the deterministic UI core, which suits principle 3.

## Event model and projections

Events record facts; everything else is derived. LedgerKit owns the event schema (D-14), so this section describes the log that LedgerKit 0.1.0 writes, then what Whisper still needs from it. Every event kind is wire format forever, which makes the schema the most expensive thing to change later.

**Envelope on every event** (0.1.0): event ID (UUIDv7), conversation ID, a per-conversation sequence number, and a timestamp. The sequence number is the only order; the timestamp is for display. Payloads are plaintext JSON until LedgerKit 0.2 adds the encryption hook (D-26, D-27).

| Event | Payload | Why it exists |
| --- | --- | --- |
| `conversationCreated` | Title | Starting point for replay |
| `instructionsChanged` | Instructions, or nil to clear them | Every later generation sees them |
| `userMessageAppended` | Message ID, text, parent message | The user's words |
| `generationStarted` | Generation ID, assistant message ID, parent, requested model | Opens a generation, and starts its provenance (FR-7) |
| `deltaAppended` | Generation ID, text | Streamed text survives a force-quit mid-stream (NFR-4). Flushed every 250 ms or 512 characters by default |
| `toolInvocationRecorded` | Generation ID, tool record (metadata only by default) | Tool calls are auditable without storing their content |
| `generationEnded` | Generation ID, outcome: completed (stop reason, token usage, resolved model), failed (typed error) or cancelled | Every failure is a designed state. A generation with no end event replays as interrupted |
| `messageEdited` | Original and replacement message IDs, text | Edit-and-branch (FR-8) |
| `activePathChanged` | Endpoint message ID | Switching between branches (FR-8) |
| `titleChanged` | Title, or nil to clear it | Renaming |

**Still needed from the log.** Each of these is planned, not built:

- A compaction event: summary, covered range, summariser model. LedgerKit 0.2 (D-27), for FR-6.
- Payload encryption under per-conversation keys, a key ID on each event, and crypto-shredding. LedgerKit 0.2 (D-26, D-27); deletion follows D-8.
- Fuller provenance for FR-7: OS build, settings and a hash of the context sent. `generationStarted` records only the requested model. Where the rest lives is not yet decided.
- Envelope fields for v2 sync: device ID, per-device sequence number and a hybrid logical clock timestamp ([V2-EXPLORATION.md](V2-EXPLORATION.md)). LedgerKit's v0.3 sync design adds them, not 0.2 (D-34, ADR-011). Until then every log has one writer, so a store migration that adds envelope columns can backfill them exactly. The schema version is not missing: LedgerKit 0.1.0 writes it in a column on every row.

Projections: LedgerKit provides the conversation list and each conversation's message tree, with its branches and active path. It also rebuilds the Foundation Models **session transcript** from the log for every request, rather than persisting it. Whisper adds a search index (FR-4) and a **privacy ledger** that lists every model load, export and network request for the user. Both are planned.

## Context-window strategy

Budget every turn against `contextSize` at runtime, never a constant: 4,096 tokens covers only a few exchanges once instructions and tool definitions are counted.

1. **Measure.** Count instructions, tools and candidate history with `tokenCount(for:)` before each request, and reserve an output budget.
2. **Window.** Keep the most recent turns verbatim.
3. **Compact.** Summarise older turns into a compaction event (LedgerKit 0.2, D-27). The summariser's fidelity is an eval (VR-2).
4. **Retrieve** (v1.x). Pull relevant older turns back in with on-device search.
5. **Escalate** (v2, opt-in, never silent). Send a long-context request to your own Mac node (experiment E1).

The UI shows a context meter and a marker where compaction happened, with the summary viewable. Because original messages stay in the log, a better model can re-summarise old conversations later; summaries of summaries are capped at one level.

## Testing and verification strategy

Deterministic layers get proofs and tests; the model gets measured. The layers, cheapest first:

| Layer | Covers | Tooling | Runs |
| --- | --- | --- | --- |
| Unit | Command handlers, projections, key hierarchy, context budgeter | Swift Testing with `ScriptedLanguageModel` | Every commit |
| Property-based | Replay determinism; the budgeter never exceeds its budget for any history | Generated event sequences | Every commit |
| Formal | Generation lifecycle: requested, streaming, finished, failed, cancelled; v2 sync protocol later | TLA+ and TLC | On spec change |
| Privacy | Egress, backup exclusion, log redaction, snapshot cover, dependency rule | Unit tests, recording proxy, static check | Every commit |
| Device integration | Real models, memory, thermals, time to first token | XCTest metrics, Instruments | Nightly or per milestone |
| Evaluations | Quality per task, per model, per OS version | Evaluations framework, stored baselines, regression thresholds | Per model change and every OS beta |

Open risk: evaluations against the system model need Apple Intelligence, which hosted CI runners probably lack. Plan for a self-hosted Mac or a device on your desk (credence 70%).

## Observability without telemetry

You still need to see what the app does; nothing about it leaves the device unless the user sends it.

- **Signposts** around each generation phase, read in Instruments alongside the Foundation Models instrument (prompts, tools, token usage) during development.
- **MetricKit** payloads (hangs, crashes, memory) stored locally, never uploaded.
- **Diagnostics export** from Settings: a redacted bundle the user can inspect, then choose to email.
- **Logging** through `Logger` with private interpolation by default; CI flags any `.public` on content-bearing values.
- **Privacy ledger**: a user-facing projection listing every network request, model load and export. In v1 the network list should be empty or show only model downloads.
