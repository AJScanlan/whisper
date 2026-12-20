# ChatFeature's reducer mirrors a conversation through ChatClient

- **Milestone**: M0, deliverable it moves: "TCA + LedgerKit skeleton with Understudy's `ScriptedLanguageModel`" (#13 part 2, slice A of three. B is Domain's public configuration (D-37); C wires Storage, Inference and the app)
- **Status**: Ready
- **Refs**: D-17, D-35, D-36, D-9, ADR-005, ADR-012, FR-1, NFR-8, T10, SP-10

## Behaviour

- ChatFeature declares `ChatClient`, a TCA dependency client with three endpoints that mirror Domain's `Conversations`: create a conversation, send text to one, and get its `AsyncStream<ConversationSnapshot>` (D-35). Its test value fails any test that calls an endpoint the test didn't override.
- The chat reducer creates a conversation when its task starts, then follows that conversation's snapshots. State shows the latest snapshot's messages as they are, including an assistant message that is streaming with empty text.
- Sending a draft that isn't blank clears the draft and sends its text to the conversation. A blank draft does nothing. If the send throws, the draft comes back.
- When the task is cancelled (the view goes away), the snapshot subscription ends.
- TCA 1.27 or later 1.x, with the `ComposableArchitecture2Deprecations` trait on, and only ChatFeature and its tests depend on it. Domain still has no TCA or Point-Free package.

## Acceptance checks

All reducer tests use an exhaustive `TestStore` with a stubbed `ChatClient`, so any action, state change or effect a test doesn't assert fails it.

- [ ] `ChatFeatureTests/taskCreatesConversationAndMirrorsSnapshots`: the stub creates conversation X and yields an empty snapshot, then one with user "hello" (complete) and an assistant message (streaming, text ""), then one with the assistant "hi there" (complete). State's messages equal each snapshot's messages in turn, and the stub's snapshots endpoint was called with X.
- [ ] `ChatFeatureTests/sendClearsDraftAndCallsClient`: with conversation X and draft "hello", sending sets the draft to "" and the stub records exactly one send of ("hello", X).
- [ ] `ChatFeatureTests/blankDraftSendsNothing`: with a draft of "  \n", sending changes no state and records no send.
- [ ] `ChatFeatureTests/failedSendRestoresDraft`: with a stub send that throws, sending "hello" clears the draft, then sets it back to "hello".
- [ ] `ChatFeatureTests/cancellingTaskEndsSubscription`: after the task is cancelled, the stub's stream reports termination, and the test ends with no effects still running.
- [ ] `Package.swift` lists `swift-composable-architecture` with `traits: ["ComposableArchitecture2Deprecations"]`, and `ComposableArchitecture` appears only in the ChatFeature and ChatFeatureTests targets' dependencies.
- [ ] `scripts/check-dependencies.sh` exits 0. Each package that TCA adds has its own line in `scripts/dependency-allowlist.txt` citing D-17.
- [ ] `scripts/ci.sh` exits 0, including the explicit import check with the new `ChatFeatureTests` target.

## Out of scope

- `ChatClient`'s live value and any `Conversations` instance. Slice C adds `live(_:)` and wires it at the composition root, once slice B gives Domain a public initializer. Until then, nothing in the app resolves `ChatClient`.
- Any change to `ChatView` or real UI, and streaming display (FR-1, M2).
- Stop, regenerate, errors on create or on the stream, conversation lists.
- Replacing `SteppedDriver` (AJScanlan/LedgerKit#2).

## Modules and privacy

- **Touches**: ChatFeature, a new ChatFeatureTests target, `Package.swift`, `Package.resolved`, `scripts/dependency-allowlist.txt`. ChatFeature still imports only Domain, DesignSystem and TCA, and Domain is unchanged.
- **Privacy**: new dependencies, yes (T10, SP-10, D-9). TCA and its transitive packages do no networking, and the allowlist check above shows exactly which packages were added. No storage, logging, keys or entitlements.

## Eval impact

None.

## Open questions

None. The client's shape follows D-35 and Domain's existing API, so no new D-id is needed. ADR-005 and D-17 already approve TCA, so no new ADR is needed either.
