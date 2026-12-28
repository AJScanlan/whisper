# A sealed store writes no conversation content in plaintext

- **Milestone**: M0, gate item it moves: "LedgerKit 0.2 tagged with encrypted payloads and a compaction event, with its own tests green" (encryption, slice 1 of 2. Slice 2 destroys the key on delete)
- **Status**: Ready
- **Refs**: SP-1, T2, T6, A5, D-26, D-27, D-43, ADR-018; LedgerKit SPEC §9.1

## Behaviour

The work is in AJScanlan/LedgerKit. SPEC §9.1 is the contract, and this slice builds all of it except deleting and overwriting.

- A store opened with a key provider reads and writes conversations exactly as a plaintext store does. On disk, its events, snapshots and titles are ciphertext.
- A store opened without a provider still holds readable JSON, and a 0.1.0 store opens with its bytes unchanged.
- An unavailable or destroyed key fails the read with its own error. It never shows as an empty conversation.
- A sealed value that was altered or moved is not trusted, and nor is a plaintext row in a sealed store.

## Acceptance checks

All but the last run in `LedgerKitTests`, in a new `SealedStoreTests.swift`, with an in-memory key provider written for the tests.

- [ ] `SealedStoreTests/noPlaintextAtRest`: a marker in the title, instructions, a message and a reply appears nowhere in the bytes of the database, `-wal` and `-shm`. The same search finds it in a plaintext store.
- [ ] `SealedStoreTests/corpusReducesTheSameWhenSealed`: every replayable corpus fixture folds to the same state from a sealed store as in memory, both from genesis and resumed from a snapshot.
- [ ] `SealedStoreTests/sealBytesMatchTheSpec`: with a fixed key and nonce, an event, a snapshot and a title each seal to the recorded bytes.
- [ ] `SealedStoreTests/movedOrAlteredValuesAreRejected`: an event moved to another sequence or conversation, given another schema version, key ID or seal version, altered by one byte, or replaced with plaintext reduces to one SPEC §6.6 row 1 diagnostic. A snapshot treated the same way is discarded, and the load still succeeds.
- [ ] `SealedStoreTests/missingKeyThrows`: reading a conversation throws `keyUnavailable` or `keyDestroyed` to match the provider's answer. The conversation list throws `keyUnavailable` for the first. For the second it returns the row with no title and `isKeyDestroyed` true.
- [ ] `SealedStoreTests/mismatchedModeIsRefused`: opening a plaintext store with a provider, or a sealed one without, throws `encryptionMismatch` and leaves the file's rows unchanged.
- [ ] `SealedStoreTests/failedCreateLeavesNothing`: if `createKey` throws, no row is written. If the genesis append fails, the provider is asked to destroy the new key.
- [ ] `SealedStoreTests/migrationKeepsPlaintextBytes`: a store file written by 0.1.0, checked in as a fixture, opens with every `events.payload` byte-identical and still of type `text`.
- [ ] `swift test` exits 0 in LedgerKit, and its CI passes on the macOS and iOS 27 jobs. No existing assertion is weakened.

## Out of scope

- `destroyKey` on delete, retrying an interrupted delete, `secure_delete`, WAL truncation and the `Formal/` model (slice 2).
- Storage's keyring, the Keychain and master-key rotation (ADR-018, M2).
- The compaction event, the file-protection option (D-42), tagging 0.2 and adopting it in Whisper.

## Modules and privacy

- **Touches**: LedgerKit's `Store/`, its README's enum list, and the demo app's exhaustive `LedgerError` switch. No Whisper module. CryptoKit is a system framework, so no dependency is added.
- **Privacy**: storage and keys, yes. `noPlaintextAtRest` proves the SP-1 claim. Tests use synthetic messages and throwaway keys only.

## Eval impact

None.

## Open questions

None blocks this slice, but [ledgerkit-verified-on-current-sdk](ledgerkit-verified-on-current-sdk.md) comes first: `swift test` can't exit 0 on Xcode 27.3 until it lands. SPEC §9.1 doesn't name the error a caller sees when `createKey` throws. The checks need only that it throws; `keyUnavailable` is the suggested case, to confirm in review.
