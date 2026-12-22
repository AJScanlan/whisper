# ADR-018: Conversation keys are wrapped, and deleting one rotates the master key

- **Status**: Accepted
- **Date**: 2026-12-22
- **Decision log**: D-43
- **Credence**: 65% (85% for the encryption design, 65% for rotation)

## Context

ADR-003 encrypts payloads inside LedgerKit under per-conversation keys, and ADR-004 deletes a conversation by destroying its key. SP-1 wraps those keys with a master key in the Keychain. Three things are still open: what LedgerKit's hook looks like, exactly what it encrypts, and how a key is destroyed.

LedgerKit 0.1.0 writes content as plaintext in three places: `events.payload`, `snapshots.payload` (the folded conversation) and `conversations.title`. The event's ID and timestamp sit inside the `events.payload` JSON too.

Destroying a wrapped key is harder than deleting its row. SQLite can leave the old bytes in [free pages](https://www.sqlite.org/pragma.html#pragma_secure_delete) or in the [write-ahead log](https://www.sqlite.org/wal.html), and flash storage can keep replaced blocks. While the master key exists, any surviving copy can be unwrapped (T2, A5). [NIST SP 800-88r1, section 2.6](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-88r1.pdf) advises cryptographic erase only when all copies of a key, or the keys wrapping it, can be sanitised. It also rules it out where the data was stored unencrypted first.

## Decision

**The hook.** LedgerKit 0.2 defines a key-provider protocol, and Whisper's Storage implements it. The provider creates, returns and destroys a conversation's key. It reports "locked, try later" and "destroyed" as different answers. LedgerKit never stores a key.

**What is encrypted.** With a provider set, LedgerKit seals the whole event record, the snapshot and the title with AES-256-GCM and a random nonce. The key ID and a format version sit beside the ciphertext in plaintext columns. The authenticated data binds each value to its place: what kind of value it is, the conversation ID, the key ID, the versions and, for events and snapshots, the sequence number.

**Where keys live.** Storage keeps the wrapped conversation keys in one keyring file, which also names the current master key. The file has the store's protection class and backup exclusion. The master key is a Keychain item, as SP-1 requires.

**Deleting a conversation.** LedgerKit stops any generation, has the provider destroy the key, then deletes the rows. To destroy a key, Storage:

1. creates a new master key
2. atomically replaces the keyring with one that omits the deleted key and wraps the rest under the new master key, and syncs it to disk
3. deletes the old master key

Step 2 is the commit point. When the app next opens the store, Storage deletes any master key the keyring doesn't name, so a crash at any step is safe. LedgerKit also turns on `secure_delete` and truncates the write-ahead log after a deletion, as a second layer.

**Existing stores.** LedgerKit refuses to open a plaintext store with a provider set. Whisper deletes its 0.1.0 development stores instead of converting them.

## Alternatives

- **Delete the wrapped key without rotating.** Less code, and `secure_delete` covers the common case. Rejected because the claim would then rest on SQLite and flash leaving no copy behind.
- **One Keychain item per conversation key, with no master key.** No keyring and no rotation. Rejected because it changes SP-1 and relies on the Keychain erasing every deleted item. Rotation relies on that for the master key only. This is the fallback if rotation proves fragile.
- **Encrypt only the message text inside each event.** Event kinds and timestamps would stay readable to `sqlite3`, which helps debugging. Rejected because it leaves more metadata exposed (T6), and each new event kind would have to remember to encrypt its content.
- **Encrypt only events.** The smallest change. Rejected because snapshots and titles would keep a plaintext copy.

## Consequences

- Event IDs, event kinds and per-event timestamps are no longer readable. Conversation IDs, sequence numbers, row sizes, and the list's created and last-event dates still are.
- Hiding event timestamps makes v2 sync harder. The store migration that backfills clock timestamps (ADR-011) now needs every conversation's key, so it runs only while the phone is unlocked. A plaintext clock column would expose the timestamps again. LedgerKit's v0.3 sync design has to settle that.
- Losing the keyring or the master key loses every conversation. Backups are off (D-15), so export is the only recovery.
- Deleting one conversation rewraps every other key. The keys are 32 bytes each, so this should be cheap, but it hasn't been measured.
- Lock handling (D-42) must write the cancelled event before Storage drops its keys from memory.
- Authenticated data catches a changed or moved row, but not a removed one or an older copy of the whole file.
- A payload is no longer readable with `sqlite3`, so LedgerKit's SPEC section 9 changes. That amendment needs its own sign-off.
- Domain has to pass the provider through without naming a LedgerKit type. This meets ADR-013's "Revisit if", so the M2 wiring needs its own decision.
- How completely iOS erases a deleted Keychain item is unverified, and stays a residual risk.

## Revisit if

- A crash test at any step of the rotation loses a key it should have kept, or leaves a deleted key recoverable.
- Deleting one of 1,000 conversations takes over 100 ms on the test iPhone. The number is a starting point, not a derived budget.
- Apple documents, or a test shows, that deleted Keychain items stay recoverable.
- LedgerKit's review declines encrypting the whole record.
