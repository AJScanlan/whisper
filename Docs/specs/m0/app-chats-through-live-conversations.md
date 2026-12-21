# The app chats through a live conversation store

- **Milestone**: M0, deliverable it moves: "TCA + LedgerKit skeleton with Understudy's `ScriptedLanguageModel`" (#13 part 2, slice C2: the last piece of #13's skeleton. C3, the store's file-protection class, waits for a decision)
- **Status**: Done
- **Refs**: D-37, ADR-013, D-35, D-36, D-11, D-17, VR-1, NFR-8, SP-2, T1

## Behaviour

- Inference hands the app the on-device system model (Foundation Models' `SystemLanguageModel.default`) together with its identity, provider `apple` and model `system`. These are plain strings: Inference doesn't depend on Domain, so the app builds Domain's `ModelIdentity` from them.
- ChatFeature has a live `ChatClient` built from a `Conversations`. Its three endpoints forward to `createConversation`, `send(_:in:)` and `snapshots(of:)`.
- `ChatView` opens on a `Conversations` and owns its store. It shows the messages' text in order, a field for the draft and a Send button, and starts the reducer's `task` when it appears. The app never needs to import TCA. Typing sends `draftChanged`, an explicit action in place of slice A's `BindableAction`: with the `ComposableArchitecture2Deprecations` trait, TCA deprecates writing state through the store, and an explicit action is its 2.0 form (`$store.draft.sending(\.draftChanged)`).
- At launch, WhisperApp opens `Conversations` with three inputs: Storage's store URL, Inference's model and that identity. It then shows `ChatView`. If either step throws, the app shows the DesignSystem placeholder saying Whisper couldn't open its conversations, and the error text never includes message content.

## Acceptance checks

- [x] `InferenceTests/systemModelIsTheDefaultWithAppleSystemIdentity`: the model is `SystemLanguageModel.default`, and the identity is provider `apple`, model `system`, with no version. That matches LedgerKit's `ModelDescriptor.appleSystem`.
- [x] `ChatFeatureTests/liveClientRoundTripsAScriptedReply`: uses `ChatClient.live` over an in-memory `Conversations` with `ScriptedLanguageModel(script: "hi there")` (VR-1). It creates a conversation and sends "hello". The snapshot stream then yields a completed user message "hello" followed by a completed assistant message "hi there".
- [x] `ChatFeatureTests/typingUpdatesDraft`: `draftChanged` sets the draft and calls no client endpoint.
- [x] `scripts/ci.sh` exits 0. This proves three things: the app-imports allowlist is `SwiftUI ChatFeature LibraryFeature ModelsFeature SettingsFeature Domain Storage Inference` (D-37) and the app imports nothing else; Inference still declares no target dependency, so the import check fails if it reaches another Whisper module; and the scheme runs InferenceTests.
- [x] Simulator step (iOS 27.0): build and launch the app.
  - The chat screen appears, with an empty transcript and a Send button.
  - Type "hello" and tap Send: "hello" appears in the transcript.
  - `xcrun simctl get_app_container booted dev.ajscanlan.whisper data` contains `Library/Application Support/Conversations/store.sqlite`.

## Out of scope

- How the reply looks or streams, which is FR-1 and comes in M2. The reply may fail if the simulator's host has no Apple Intelligence. The simulator step checks only the user's message and the store file.
- Model availability UI, and the open model (D-20).
- Reopening the last conversation, which belongs to the Library feature. Each launch starts a new conversation.
- The store's file-protection class (C3).

## Modules and privacy

- **Touches**:
  - Inference, and a new InferenceTests target.
  - ChatFeature: `ChatClient.live` and `ChatView`.
  - ChatFeatureTests, which gains Understudy (test-only, as with DomainTests).
  - WhisperApp: imports, linked products and the allowlist in `ci.sh`.
  - All within ARCHITECTURE.md's rules. Features still import only Domain and DesignSystem.
- **Privacy**:
  - **Storage:** the app now writes the store to Storage's backup-excluded directory. The simulator step proves the location, and C1's checks prove the exclusion.
  - No egress, logging, keys or entitlements change. The launch error path logs nothing.

## Eval impact

None. No instructions, sampling or context budget change. The system model was already the M0 default.

## Open questions

None for this slice. C3 needs `/decision` on the store's file-protection class.
