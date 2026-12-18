# ADR-011: v2 sync envelope fields wait for LedgerKit's sync design

- **Status**: Accepted
- **Date**: 2026-12-17
- **Decision log**: D-34
- **Credence**: 75%

## Context

v2 sync (experiment E2 in [V2-EXPLORATION.md](../V2-EXPLORATION.md)) replicates per-device logs. It needs each event to carry a device ID, a per-device sequence number and a hybrid logical clock (HLC) timestamp. ADR-002 planned an envelope "designed for v2 sync now", because every event kind is wire format forever.

LedgerKit 0.1.0 has none of those three fields. It already provides UUIDv7 event IDs, and it writes a `schema_version` column on every events row (LedgerKit SPEC §9). LedgerKit 0.2 changes the envelope during M0 anyway, to add a key ID (D-26, D-27), which makes it the cheapest moment to add more. LedgerKit's own roadmap leaves sync to a paper-first design doc in v0.3.

Envelope fields survive crypto-shredding (THREAT-MODEL.md, residual risks; D-8). A device ID on every event would be a stable identifier that outlives even delete-everything (SP-12), and v1 has no use for it.

## Decision

LedgerKit 0.2 adds the key ID and nothing else to the envelope. The device ID, the per-device sequence number and the HLC timestamp are designed in LedgerKit's v0.3 sync design doc. Until they land, every Whisper log has exactly one writer, the device that created it, so a store migration can backfill them exactly.

## Alternatives

- **All three in 0.2.** No migration later. But it fixes their shapes before any sync design exists. It also puts a stable device ID on every event that outlives deletion, and it adds to an M0 that is already five weeks (D-27).
- **Reserved, empty slots in 0.2.** This saves a column migration, but empty slots are wire format too, and their shapes would still be guesses. A nullable field that every v1 row leaves empty tells a reader nothing that the schema version doesn't already tell them.

## Consequences

- The backfill is exact only because of the single writer. Each existing row gets this device's ID, its per-conversation sequence becomes its per-device sequence, and its HLC is derived from its timestamp, with the sequence breaking ties if the wall clock went backwards.
- The backfill is a store migration that adds envelope columns, not a decode-time upcaster: upcasters reshape payloads, and these fields live on the envelope. It never rewrites payload bytes, because moving a log moves its original bytes (LedgerKit ADR-001).
- M0's envelope change stays limited to the key ID.
- Until v0.3, envelopes carry no identifier that is stable across conversations.
- The migration is real work owed before E2 starts, and LedgerKit's frozen corpus has to cover it.

## Revisit if

- Anything writes events to a conversation from a second device before v0.3 lands. A Mac inference node (Q4) that appends events itself would count.
- LedgerKit's sync design needs an envelope field that can't be derived from event ID, conversation ID, sequence and timestamp.
- E2 is scheduled to start before LedgerKit's sync design doc exists.
