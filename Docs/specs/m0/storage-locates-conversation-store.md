# Storage gives the conversation store a backup-excluded location

- **Milestone**: M0, deliverable it moves: "TCA + LedgerKit skeleton with Understudy's `ScriptedLanguageModel`" (#13 part 2, slice C1. C2 wires Inference, the app and `ChatClient.live` onto this URL; C3, the store's file-protection class, waits for a decision)
- **Status**: Ready
- **Refs**: SP-2, T1, A4, D-15, Q5, D-37, ADR-013, ADR-003

## Behaviour

- Storage hands the app the conversation store's file URL, `store.sqlite` inside a `Conversations` directory. The directory sits under a base directory, which defaults to the app's Application Support and can be overridden by tests. This is the URL D-37 says Storage supplies.
- Before returning, Storage creates the directory and its parents if they're missing, and marks the directory excluded from backups (SP-2, D-15, T1). Excluding the directory also excludes the database and its `-wal` and `-shm` files, whenever LedgerKit creates them.
- Asking again returns the same URL without failing, and sets the exclusion again if it was lost.
- Storage doesn't create the database file; LedgerKit opens it.

## Acceptance checks

All but the last run in a new `StorageTests` target, against a new temporary base directory per test unless the test says otherwise.

- [ ] `StorageTests/storeURLIsInsideConversationsDirectory`: the returned URL is `<base>/Conversations/store.sqlite`, the directory exists, and no file exists at the URL.
- [ ] `StorageTests/storeDirectoryIsExcludedFromBackup`: the directory's `isExcludedFromBackup` resource value is `true`.
- [ ] `StorageTests/askingAgainIsStableAndReexcludes`: clear the directory's exclusion, then ask again. The URL is the same, nothing throws, and the exclusion is `true` again.
- [ ] `StorageTests/defaultBaseIsApplicationSupport`: with no base given, the URL's directory is `URL.applicationSupportDirectory/Conversations`.
- [ ] `scripts/ci.sh` exits 0. The scheme runs StorageTests, and the import check shows Storage imports Foundation only.

## Out of scope

- The store's file-protection class (C3). LedgerKit sets `completeUntilFirstUserAuthentication` on the database files at every open, which overrides any protection Storage gives the directory. Changing that needs a decision on the class, including what happens to a reply still being written when the phone locks, and probably a LedgerKit change.
- Encryption, keys and crypto-shredding (SP-1, LedgerKit 0.2's hook, ADR-003).
- Inference's model, the app's wiring and `ChatClient.live` (C2).

## Modules and privacy

- **Touches**: Storage, a new StorageTests target, the scheme. Storage gains no dependency, so it stays within ARCHITECTURE.md's rules.
- **Privacy**: storage, yes. Checks 2 and 3 prove the backup exclusion that T1 and A4 need. No egress, logging, keys or entitlements.

## Eval impact

None.

## Open questions

None for this slice. C3 needs `/decision` on the store's file-protection class before it can be specced.
