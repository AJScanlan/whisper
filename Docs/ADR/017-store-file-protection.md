# ADR-017: The conversation store uses complete file protection

- **Status**: Accepted
- **Date**: 2026-12-21
- **Decision log**: D-42
- **Credence**: 75%

## Context

SP-2 asks for complete file protection wherever background work allows. D-26, ADR-003, D-37 and A5's mitigation already state that the store has it. The code doesn't do that yet. LedgerKit 0.1.0 sets `completeUntilFirstUserAuthentication` on `store.sqlite`, `-wal` and `-shm` every time it opens the store (`SQLitePersistenceStore.protectFiles(at:)`), and that overrides whatever class Storage gives the `Conversations` directory. Under that class, files stay readable on a locked phone that has been unlocked once since boot. That is the state a seized phone is usually in (A5).

Once LedgerKit 0.2's encryption hook ships, payloads are encrypted under per-conversation keys, wrapped by a master key that is when-unlocked and this-device-only (SP-1). So on a locked phone the file class decides who can read envelope metadata: conversation IDs, sequence numbers and timestamps (T6). It also means Whisper can't encrypt a new payload while the phone is locked. A weaker class would allow writes that couldn't be encrypted anyway.

Under `complete`, SQLite fails with `SQLITE_IOERR` or `SQLITE_AUTH` once the phone is locked and the files become unavailable ([GRDB, Database Connections](https://swiftpackageindex.com/groue/GRDB.swift/documentation/grdb/databaseconnections)). A reply still streaming at that point needs an ending.

LedgerKit's ADR-003 calls its class a floor. It names one trigger for adding an option: an app that needs `complete` on the database itself.

## Decision

The store, its `-wal` and `-shm` files and the `Conversations` directory use `FileProtectionType.complete`. Storage sets the class on the directory, so sidecars created later inherit it. LedgerKit 0.2 gains an additive `PersistenceConfiguration` option for the class it applies at open, with today's floor as the default. When the app is told protected data will become unavailable, it has Domain stop any generation in progress. Domain writes that generation's terminal event as cancelled while the files are still writable, and the user can regenerate it after unlocking.

## Alternatives

- **Keep LedgerKit's floor, `completeUntilFirstUserAuthentication`.** No code change, and no lock handling. Rejected because envelope metadata stays readable to A5 on any phone unlocked since boot. D-26, ADR-003, D-37 and A5 would all have to step back from a claim they already make.
- **`completeUnlessOpen`.** Files already open stay writable after lock. New files can be created while locked too, but a file that has been closed can't be opened again until unlock (`NSFileManager.h`). Rejected because the store would then work while locked only as long as every SQLite connection and sidecar stayed open, which Whisper doesn't control. A store left open would also stay readable to the app after lock. It still needs the LedgerKit option, and SP-1's when-unlocked key means the extra writes couldn't be encrypted anyway.
- **Let a lock surface as an interruption.** Do nothing at lock time, let the next append fail, and let LedgerKit derive `.interrupted` from the missing terminal when the store reopens (LedgerKit SPEC I5). Less code, but a lock would look like a crash, and every lock would produce I/O errors that have to be kept out of the logs.

## Consequences

- The claims in D-26, ADR-003, D-37 and A5 become true in code, once LedgerKit 0.2 ships the option.
- LedgerKit 0.2's M0 scope grows by one additive option (D-27).
- No reply finishes while the phone is locked. iOS suspends a backgrounded app soon after lock anyway, so this costs little in v1.
- The app observes protected-data notifications and needs a test that a cancel written at lock reduces to a cancelled message.
- A write that still loses the race to eviction surfaces as `.interrupted` on the next open. That is correct, but it is the path the decision tries to avoid.
- Storage's directory protection needs a device check. The simulator doesn't enforce data protection classes.

## Revisit if

- A v1 feature has to write while the phone is locked, such as background generation through a continued-processing task, or a Live Activity that streams a reply.
- On a real device, the window between the will-become-unavailable notification and eviction is too short to write the terminal event reliably.
- LedgerKit's own review declines the option under its ADR-003, so Whisper would have to reapply the class after every open.
