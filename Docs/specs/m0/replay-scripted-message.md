# A scripted message replays from the event log

- **Milestone**: M0, gate item it moves: "a test sends a message through the scripted model and replays it from the event log"
- **Status**: Done
- **Refs**: VR-1, VR-7, NFR-8, FR-1, T10, SP-6, D-14, D-27, D-10

## Behaviour

- Whisper depends on LedgerKit 0.1.0 (`.upToNextMinor(from: "0.1.0")`). Domain links the `LedgerKit` product. Only `DomainTests` links `Understudy`, so no shipping target can reach `ScriptedLanguageModel`.
- A test sends a user message through LedgerKit's `ConversationStore`, using a `GenerationDriver` over a `ScriptedLanguageModel`. The scripted reply comes back as a finished assistant message on the active path.
- After that store is dropped, a new `ConversationStore` opened on the same SQLite file, with snapshots out of the way, rebuilds the same `Conversation` by folding the log from genesis.

## Acceptance checks

- [x] `DomainTests/scriptedReplyIsRecorded`: after `send("hello")` against `ScriptedLanguageModel(script: "hi there")`, the returned `Outcome` is `.completed` and `activeMessages` is a user message "hello" followed by an assistant message "hi there".
- [x] `DomainTests/replayYieldsSameConversation`: the store writes to a temporary `.sqlite(at:)` file with `snapshots: .refreshing(afterEachGeneration: false, orAfterEvents: .max)`. A second store opened on that file returns a `Conversation` equal (`==`) to the one the first store returned, with empty `diagnostics`.
- [x] Adding `import Understudy` to any file in `Sources/` makes `scripts/ci.sh` exit non-zero. Checked once by hand in `Sources/Domain`, then reverted.
- [x] `scripts/check-dependencies.sh` exits 0 with exactly `grdb.swift` and `ledgerkit` on the allowlist. A `jq` check on `Package.resolved` stood in here until that gate existed ([dependency-allowlist-gate](dependency-allowlist-gate.md)).
- [x] `scripts/check-privacy.sh` exits 0, and `scripts/ci.sh` exits 0.
- [x] The `CI` workflow is green on this PR, which proves the hosted runner resolves LedgerKit from its public tag.

## Out of scope

TCA and the ChatFeature client (the next slice). A Domain API of commands and projections: the tests call LedgerKit directly. Encryption, file protection and backup exclusion (SP-1, SP-2): those wait for LedgerKit 0.2's hook and the Storage module. VR-7's property test over generated logs belongs to M2. The `Package.resolved` allowlist gate.

## Modules and privacy

- **Touches**: Domain (gains LedgerKit) and DomainTests (gains Understudy), within the ARCHITECTURE.md dependency rules.
- **Privacy**: two dependencies are added, LedgerKit and GRDB (T10). The `Package.resolved` check pins that set. The only storage is a temporary file in the test run. No app target persists anything yet, so plaintext payloads in 0.1.0 reach no device.

## Eval impact

None.

## Open questions

None.
