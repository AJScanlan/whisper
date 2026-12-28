# A sealed store writes no conversation content in plaintext

- **Milestone**: M0, gate item it moves: "LedgerKit 0.2 tagged with encrypted payloads and a compaction event, with its own tests green" (encryption, slice 2 of 3)
- **Status**: Ready
- **Refs**: SP-1, T2, T6, A5, D-26, D-27, D-43, ADR-018; LedgerKit SPEC §6.6, §9.1, §10

## Behaviour

The work is in AJScanlan/LedgerKit, on top of [migrate-plaintext-store-intact](migrate-plaintext-store-intact.md). SPEC §9.1 is the contract, and this slice builds the rest of it except deleting and overwriting.

- A store opened with a key provider reads and writes conversations exactly as a plaintext store does. On disk, its events, snapshots and titles are ciphertext.
- A store opened without a provider still holds readable JSON.
- An unavailable or destroyed key fails the read or write with its own error. It never shows as an empty conversation.
- A sealed value that was altered or moved is not trusted, and nor is a plaintext row in a sealed store. Each costs that one value, not the store.

## Acceptance checks

All but the last run in `LedgerKitTests`, in a new `SealedStoreTests.swift`, with an in-memory key provider written for the tests.

- [ ] `SealedStoreTests/noPlaintextAtRest`: a marker in the title, instructions, a message and a reply appears nowhere in the bytes of the database, `-wal` and `-shm`. The same search finds it in a plaintext store.
- [ ] `SealedStoreTests/corpusReducesTheSameWhenSealed`: every replayable corpus fixture folds to the same state from a sealed store as in memory, both from genesis and resumed from a snapshot.
- [ ] `SealedStoreTests/sealBytesMatchTheSpec`: with a fixed key and nonce, an event, a snapshot and a title each seal to the expected bytes. A checked-in script produces those bytes with an AES-GCM implementation other than CryptoKit, so the test checks the format and not only that it hasn't changed.
- [ ] `SealedStoreTests/movedOrAlteredValuesAreRejected`: an event moved to another sequence or conversation, given another schema version, key ID or seal version, altered by one byte, or replaced with plaintext reduces to one SPEC §6.6 row 1 diagnostic. A snapshot treated the same way is discarded, and the load still succeeds. A title that won't open is listed as `nil`.
- [ ] `SealedStoreTests/missingKeyThrows`: reading a conversation, or setting its title, throws `keyUnavailable` or `keyDestroyed` to match the provider's answer, and writes nothing. The conversation list throws `keyUnavailable` for the first. For the second it returns the row with no title and `isKeyDestroyed` true.
- [ ] `SealedStoreTests/keyLostMidReplyInterrupts`: when the key becomes unavailable after a reply's first flush, `send` throws `keyUnavailable` and no terminal event is written. An attached projection keeps its last value. Once the key is back, a fresh store reads the reply as `.interrupted`.
- [ ] `SealedStoreTests/mismatchedModeIsRefused`: opening the 0.1.0 fixture with a provider, or a sealed store without one, throws `encryptionMismatch` and leaves the schema and rows unchanged.
- [ ] `SealedStoreTests/mixedStoreStillOpens`: a sealed store with one plaintext event, and one whose only conversation has no title, both reopen with a provider.
- [ ] `SealedStoreTests/failedCreateLeavesNothing`: if `createKey` throws, `createConversation` throws `keyUnavailable`, or `CancellationError` if that was the cause, and no row is written. If the genesis append fails or is cancelled, the provider is asked to destroy the new key, from a task that isn't cancelled.
- [ ] `xcrun swift test` exits 0 in LedgerKit, and its CI passes on the macOS and iOS jobs. No existing assertion is weakened.

## Out of scope

- `destroyKey` on delete, retrying an interrupted delete, `secure_delete`, WAL truncation and the `Formal/` model (slice 3). Until then, deleting a sealed conversation removes its rows but leaves its key, so 0.2 can't be tagged between the two.
- Storage's keyring, the Keychain and master-key rotation (ADR-018, M2).
- The compaction event, the file-protection option (D-42), tagging 0.2 and adopting it in Whisper.

## Modules and privacy

- **Touches**: LedgerKit's `Store/`, its README's enum list, and the demo app's exhaustive `LedgerError` switch. No Whisper module. CryptoKit is a system framework, so no dependency is added.
- **Privacy**: storage and keys, yes. `noPlaintextAtRest` proves the SP-1 claim. Tests use synthetic messages and throwaway keys only.

## Eval impact

None.

## Open questions

None. Alexander signed off four additions to LedgerKit's SPEC on 2026-12-28, which the checks above assume. They must be merged there before this slice starts.

- A throwing `createKey` surfaces as `keyUnavailable`.
- Opening with a provider refuses a store only if it has events and none are sealed. A stray plaintext row is quarantined.
- `CHECK` constraints tie a value's type to its key ID, and an untitled row has no key ID.
- A title that won't open is listed as `nil`.
