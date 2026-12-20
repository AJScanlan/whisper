# ADR-012: Features own their TCA clients; Domain owns the snapshots

- **Status**: Accepted
- **Date**: 2026-12-18
- **Decision log**: D-35, D-36
- **Credence**: 80%

## Context

ADR-005 has features read conversation history and send commands through a TCA dependency client, and ARCHITECTURE.md calls what they read "an async stream of snapshots". Neither said which module declares the client or what type a snapshot is. Two facts force the question. LedgerKit 0.1.0 has no `AsyncSequence` of changes on purpose (its D28): it offers a `@MainActor @Observable` `ConversationProjection` instead. And the CI import check fails any undeclared module dependency, so a Feature module can't import LedgerKit (NFR-8). Domain must stay free of UI frameworks, and every package added to it is one more on the allowlist (T10, SP-10). Issue #13, the chat client skeleton, needs the answer.

## Decision

Each feature declares its own TCA dependency client, starting with ChatFeature's `ChatClient`, whose live value wraps a plain async Domain API (D-35). Domain maps LedgerKit's projection to its own `Sendable` snapshot types, such as `ConversationSnapshot`, and yields them as an `AsyncStream`. No LedgerKit type crosses into a Feature module (D-36).

## Alternatives

- **One client declared in Domain with swift-dependencies' `@DependencyClient`.** Every feature would share one client and one test seam. Rejected: Domain would gain swift-dependencies and its own dependencies for a convenience only the UI layer uses.
- **Re-export LedgerKit's `Conversation` through Domain.** No mapping code to write. Rejected: reducer state would hold LedgerKit's types, so a LedgerKit schema change would ripple into every feature, and the import check would need an exception.

## Consequences

Domain stays testable without TCA, and DomainTests prove the snapshot stream against the scripted model (VR-1). Reducer tests stub `ChatClient` and never touch LedgerKit. The cost is a mapping layer that must follow LedgerKit's message states (`complete`, `streaming`, `failed`, `cancelled`, `interrupted`) and a live client to wire in each feature. Snapshots are values, so a stream at display cadence copies the conversation on each change. That is cheap at M0's sizes and unmeasured beyond them.

## Revisit if

A profile on a long conversation shows snapshot copying in the hot path, or three or more features end up declaring clients with the same commands.
