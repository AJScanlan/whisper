# ADR-002: Event sourcing through LedgerKit

- **Status**: Proposed
- **Date**: 2026-12-16
- **Decision log**: — (principle 4; D-14 makes Whisper LedgerKit's reference app)
- **Credence**: 80%

## Context

Conversation history must be durable, exportable, deletable and carry per-message provenance (P3, FR-7), with edit-and-branch (FR-8) and sync-readiness for v2 ([V2-EXPLORATION.md](../V2-EXPLORATION.md#what-v1-must-do-now-to-keep-v2-cheap)).

## Decision

History is an append-only event log in LedgerKit. Screens and the Foundation Models session transcript are projections of it ([ARCHITECTURE.md](../ARCHITECTURE.md#event-model-and-projections)). LedgerKit owns durable state; TCA reducers hold UI state only.

## Alternatives

SwiftData models as the source of truth: simpler, but loses provenance, branching and sync-readiness.

## Consequences

The event schema becomes the most expensive thing to change, so the envelope is designed for v2 sync now. Replay determinism needs property tests (VR-7). Whisper's needs drive LedgerKit's roadmap (learning goal L4).

> **Superseded in part (D-34):** the sync fields (device ID, per-device sequence number and HLC timestamp) are not designed now. They wait for LedgerKit's v0.3 sync design, and logs keep a single writer until then, so they can be backfilled exactly ([ADR-011](011-sync-envelope-timing.md)).

## Revisit if

LedgerKit cannot meet a Must requirement in time for its milestone gate.
