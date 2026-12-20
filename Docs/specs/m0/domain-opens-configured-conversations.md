# Domain opens Conversations from a public configuration

- **Milestone**: M0, deliverable it moves: "TCA + LedgerKit skeleton with Understudy's `ScriptedLanguageModel`" (#13 part 2, slice B of three. A was ChatFeature's reducer; C wires Storage, Inference, the app and `ChatClient.live`)
- **Status**: Ready
- **Refs**: D-37, ADR-013, D-11, D-20, D-36, NFR-8, FR-1, SP-2, T1

## Behaviour

- A module outside Domain can build a working `Conversations` from a public, Domain-owned configuration (D-37). The configuration has three parts:
  - a store location, either a file URL or in memory
  - the model, as Foundation Models' `any LanguageModel` (D-11)
  - a model identity: provider, model and an optional version
- A file store keeps its conversations: a second `Conversations` opened at the same URL shows what the first one recorded.
- Each reply records the configured model identity in the event log, as LedgerKit's model descriptor.
- Domain's public API still names no LedgerKit type, and `import LedgerKit` stays internal (D-36, NFR-8).

## Acceptance checks

Checks 1–3 live in a new `DomainTests/ConfigurationTests.swift`. It uses plain `import Domain`, not `@testable`, so it compiles only against public API. The model is Understudy's `ScriptedLanguageModel`.

- [ ] `DomainTests/inMemoryConfigurationReplies`: the store is in memory and the script is "hi there". Sending "hello" ends in a snapshot whose messages are exactly user "hello" (complete), then assistant "hi there" (complete).
- [ ] `DomainTests/fileConfigurationPersistsAcrossInstances`: the store is a file in a new temporary directory. The test sends "hello" and waits for the reply to complete, then releases that instance and opens a second `Conversations` at the same URL. The second one's first snapshot of the same conversation has the same two messages.
- [ ] `DomainTests/replyRecordsModelIdentity`: the store is a file and the identity is ("understudy", "scripted", "1"). After the reply completes and the instance is released, the test opens a LedgerKit `ConversationStore` at that URL. The assistant message's `model` there equals `ModelDescriptor(provider: "understudy", model: "scripted", version: "1")`.
- [ ] The `TODO(#13)` on `Conversations`' internal initializer is gone, and the existing DomainTests pass unchanged.
- [ ] `scripts/ci.sh` exits 0. That covers Domain's check that it imports LedgerKit internally, and the build, which fails if a public signature names an internally imported type.

## Out of scope

- Choosing the store's path, complete file protection and backup exclusion. These belong to Storage in slice C (SP-2, T1). LedgerKit applies `completeUntilFirstUserAuthentication` to its own files, so slice C has to check that the database still ends up with complete protection.
- Which model and identity the app uses (Inference, slice C), and the WhisperApp wiring and `ChatClient.live`.
- Encryption, keys and LedgerKit 0.2's encryption hook (ADR-003).

## Modules and privacy

- **Touches**: Domain and DomainTests only. Domain gains a FoundationModels import, which is the D-11 witness and not a UI framework, so it stays within ARCHITECTURE.md's rules. No new package.
- **Privacy**: none new. The store is written only where the caller points it, and the tests use a temporary directory. Storage's protection and backup claims come in slice C, with its own checks.

## Eval impact

None.

## Open questions

None. D-37 and ADR-013 settle the configuration's shape. Who builds the model identity for the system model is slice C's to work out, and it doesn't block this slice.
