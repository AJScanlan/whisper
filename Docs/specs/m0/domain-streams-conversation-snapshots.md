# Domain streams conversation snapshots

- **Milestone**: M0, deliverable it moves: "TCA + LedgerKit skeleton with Understudy's `ScriptedLanguageModel`" (part 1 of #13; part 2 adds TCA and the reducer)
- **Status**: Done
- **Refs**: D-35, D-36, ADR-012, D-17, D-14, FR-1, VR-1, NFR-8, T10

## Behaviour

- Domain has a chat API that creates a conversation, sends a user message, and returns an `AsyncStream<ConversationSnapshot>` for a conversation (D-36).
- A `ConversationSnapshot` is a `Sendable`, `Equatable` value: the conversation's ID and its active path in order. Each message carries an ID, a role (user or assistant), its text (the partial text while streaming), and a status that mirrors LedgerKit's `MessageState`: complete, streaming, failed, cancelled or interrupted. IDs are Domain's own types.
- A new subscriber gets the current state first, then one snapshot per change. A reply that's still streaming shows up as an assistant message with status streaming and the text so far.
- Domain imports LedgerKit only as `internal import`, so the compiler rejects any public Domain declaration that names a LedgerKit type. `scripts/ci.sh` enforces the import form.

## Acceptance checks

- [x] `DomainTests/newConversationSnapshotIsEmpty`: the first snapshot for a newly created conversation has that conversation's ID and no messages.
- [x] `DomainTests/sendStreamsToCompletedReply`: after a send of "hello" with the script "hi there", the stream yields a snapshot whose messages are user "hello" (complete) then assistant "hi there" (complete). No snapshot before it has an assistant message with status failed, cancelled or interrupted.
- [x] `DomainTests/streamingReplyShowsPartialText`: with a driver that emits "hi", then parks at a gate, then emits " there", the stream yields a snapshot with an assistant message of status streaming and text "hi" before the gate opens, and a complete "hi there" after. This check uses `SteppedDriver`, a `GenerationDriving` double in DomainTests, not `ScriptedLanguageModel`: through a real session, Foundation Models may hand out no text while the model is parked, so the partial can be empty (LedgerKit's `projectionFollowsARealStream`). The double goes once LedgerKit ships a public one (AJScanlan/LedgerKit#2).
- [x] `DomainTests/failedReplyIsFailed`: with a script that fails, the last snapshot's assistant message has status failed.
- [x] Changing `internal import LedgerKit` to `import LedgerKit` in any file in `Sources/Domain` makes `scripts/ci.sh` exit non-zero. Checked once by hand, then reverted.
- [x] `scripts/check-dependencies.sh` exits 0 with the allowlist unchanged, and `scripts/ci.sh` exits 0.

Tests reach the scripted model through an internal initializer that takes a LedgerKit `GenerationDriving`, using `@testable import Domain`. No public API takes a driver yet.

## Out of scope

TCA, `ChatClient` and the ChatFeature reducer (part 2 of #13). A public way to build the chat API with a real store and model witness: that comes with part 2's live client, which also needs a store location. Stop, regenerate, edit and branch switching (FR-1, FR-8), so tests for the cancelled and interrupted statuses wait for stop in M2. Their mapping still lands here. Error detail on a failed message. Conversation lists and deletion. VR-7's property test (M2).

## Modules and privacy

- **Touches**: Domain and DomainTests, plus `scripts/ci.sh`. Domain still depends only on LedgerKit; no Feature module changes.
- **Privacy**: none. No new dependency, no egress, and no persistence beyond in-memory or temporary test stores. Domain adds no logging.

## Eval impact

None.

## Open questions

None. Part 2 needed a decision on how the app supplies the store location and the model witness to Domain's public API; D-37 settles it. That decision didn't block this slice.
