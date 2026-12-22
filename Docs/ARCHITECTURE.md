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
| WhisperApp | Composition root, scenes, lifecycle; builds Domain from Storage's store location and Inference's model (D-37); tells Domain to end a generation in progress when protected data is about to become unavailable (D-42) | Feature modules; Domain, Storage and Inference for wiring only | — |
| Features (Chat, Library, Models, Settings) | TCA reducers and views; view state as enums | Domain, DesignSystem | Storage, Inference, ModelDelivery, NetworkEgress |
| Domain | Commands to events, projections, context budgeting, provenance | LedgerKit, and Inference and ModelDelivery through witnesses | UI frameworks, NetworkEgress |
| Inference | `LanguageModelSession` over every backend; backend registry; measurement hooks | FoundationModels, Core AI, MLX Swift LM | Storage, NetworkEgress |
| LedgerKit (own repo) | Event log, projections, schema evolution, replay | A storage protocol | Anything Whisper-specific |
| Storage | Store location, encrypted store, key hierarchy, the keyring of wrapped conversation keys (D-43), crypto-shredding, backup exclusion, complete file protection on the store's directory (D-42) | CryptoKit, Security, LedgerKit’s encryption hook (ADR-018) | NetworkEgress |
| ModelDelivery | Curated catalog, licence metadata, Background Assets, hash checks | BackgroundAssets, CryptoKit, NetworkEgress | Domain, Storage |
| NetworkEgress | The only networking code; allowlist; records every request for the privacy page | Foundation networking | Everything else |
| DesignSystem | Components, tokens, accessibility helpers, Markdown renderer with remote loading disabled | SwiftUI | Domain |
| EvalSuite (test target) | Evaluation suites, datasets, baselines | Inference, Domain | Shipping targets |
| Labs | Spikes behind flags | Anything | Imported by any production module |

If Apple-hosted Background Assets prove reliable, NetworkEgress ships empty: the system downloads models, and the app links no networking code. Credence 60%.

## Key decisions

Each design choice is a D-id in [DECISIONS.md](DECISIONS.md), and each one with real alternatives has an ADR in the [ADR index](ADR/README.md) (D-41).

ADR-003 and ADR-018 depend on the encryption hook added in LedgerKit 0.2 during M0 (D-27), and ADR-017 on that release's file-protection option (D-42). [GRDB 7.10 added SQLCipher support through Swift Package Manager](https://forums.swift.org/t/grdb-v7-10-0-android-linux-windows-and-sqlcipher-swiftpm/84754), though it still needs a forked manifest.

**TCA and LedgerKit boundary.** LedgerKit is the only source of truth for conversation history. Domain maps LedgerKit's projection to its own `Sendable` snapshot types, such as `ConversationSnapshot`, and yields them as an `AsyncStream`, so no LedgerKit type reaches a Feature module (D-36). Each feature reads those snapshots and sends commands through its own TCA dependency client, such as ChatFeature's `ChatClient`, whose live value wraps the plain async Domain API; Domain depends on no TCA package (D-35). Reducer state mirrors only what the screen shows. TCA's exhaustive `TestStore` then pins down the deterministic UI core, which suits principle 3.

## Event model and projections

Events record facts; everything else is derived. LedgerKit owns the event schema (D-14), so this section describes the log that LedgerKit 0.1.0 writes, then what Whisper still needs from it. Every event kind is wire format forever, which makes the schema the most expensive thing to change later.

**Envelope on every event** (0.1.0): event ID (UUIDv7), conversation ID, a per-conversation sequence number, and a timestamp. The sequence number is the only order; the timestamp is for display. Payloads are plaintext JSON until LedgerKit 0.2 adds the encryption hook (D-26, D-27). The hook then encrypts the event ID and timestamp along with the payload (D-43).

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
- Encryption of event records, snapshots and titles under per-conversation keys, a key ID beside each, and crypto-shredding. LedgerKit 0.2 (D-26, D-27, D-43); deletion follows D-8 and ADR-018.
- A file-protection option, so the store opens under `complete` instead of LedgerKit's `completeUntilFirstUserAuthentication` floor. LedgerKit 0.2 (D-42, ADR-017).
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

Evaluations against the system model need Apple Intelligence, so they run on a self-hosted Mac from M1 (Q16).

## Observability without telemetry

You still need to see what the app does; nothing about it leaves the device unless the user sends it.

- **Signposts** around each generation phase, read in Instruments alongside the Foundation Models instrument (prompts, tools, token usage) during development.
- **MetricKit** payloads (hangs, crashes, memory) stored locally, never uploaded.
- **Diagnostics export** from Settings: a redacted bundle the user can inspect, then choose to email.
- **Logging** through `Logger` with private interpolation by default; CI flags any `.public` on content-bearing values.
- **Privacy ledger**: a user-facing projection listing every network request, model load and export. In v1 the network list should be empty or show only model downloads.
