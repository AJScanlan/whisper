# A 0.1.0 store opens under the sealed-ready schema with its bytes intact

- **Milestone**: M0, gate item it moves: "LedgerKit 0.2 tagged with encrypted payloads and a compaction event, with its own tests green" (encryption, slice 1 of 3)
- **Status**: Ready
- **Refs**: SP-1, D-27, D-43, ADR-018; LedgerKit SPEC §6.6, §9.1, ADR-001

## Behaviour

The work is in AJScanlan/LedgerKit. It builds the "Physical shape" part of SPEC §9.1, and nothing is encrypted yet.

- A store written by LedgerKit 0.1.0 opens, reads the same, and keeps every event's bytes.
- The three tables can hold sealed values, and the database refuses a half-sealed row.
- An event row of the wrong type costs that row, not the conversation, and never crashes the app. `ANY` drops the type guarantee the loader relies on today.

## Acceptance checks

All but the last run in `LedgerKitTests`, in a new `StoreMigrationTests.swift`. They inspect and edit files through the system SQLite library, not through LedgerKit.

- [ ] `StoreMigrationTests/migrationKeepsPlaintextBytes`: a store file written by the `0.1.0` tag, checked in as a fixture, opens with every `events.payload` byte-identical and still of type `text`.
- [ ] `StoreMigrationTests/migratedStoreReadsTheSame`: each conversation in that file folds to the same state as its corpus fixture in memory, and the conversation list keeps its titles, dates and order.
- [ ] `SealedRowShapeTests/halfSealedRowsAreRefused`: a `CHECK` constraint rejects a row with only one of `key_id` and `seal_version`, in all three tables. It also rejects a text payload or title with a key ID, and a blob one without. `wholeRowsAreAccepted` is its control: every well-formed row, sealed or plaintext, goes in.
- [ ] `StoreMigrationTests/wrongTypedPayloadIsQuarantined`: with constraints switched off, an event payload changed to an integer or to a blob reduces to one SPEC §6.6 row 1 diagnostic, and the other rows load.
- [ ] `xcrun swift test` exits 0 in LedgerKit, and its CI passes on the macOS and iOS jobs. No existing assertion is weakened.

## Out of scope

- The key provider, sealing and `encryptionMismatch` ([seal-content-at-rest](seal-content-at-rest.md), slice 2).
- Destroying keys on delete (slice 3).

## Modules and privacy

- **Touches**: LedgerKit's `Store/`, and its test resources. No public API and no Whisper module.
- **Privacy**: storage, yes, but no claim changes: content is still plaintext after this slice. The fixture holds synthetic messages only.

## Eval impact

None.

## Open questions

None. The `0.1.0` tag builds on Xcode 27.3 (checked 2026-12-28), so the fixture can be made.
