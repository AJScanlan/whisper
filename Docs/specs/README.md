# Slice specs

Half-page specs, one per slice of work. Each one is the contract that the tests, the implementation and the review check against (PROCESS.md). The `/slice` skill writes them.

| Milestone | Slice | Status |
| --- | --- | --- |
| M0 | [CI is green on a Swift 6 skeleton](m0/ci-green-skeleton.md) | Done |
| M0 | [A scripted message replays from the event log](m0/replay-scripted-message.md) | Done |
| M0 | [An unapproved package fails CI](m0/dependency-allowlist-gate.md) | Done |
| M0 | [Domain streams conversation snapshots](m0/domain-streams-conversation-snapshots.md) | Done |
| M0 | [ChatFeature's reducer mirrors a conversation through ChatClient](m0/chat-reducer-mirrors-snapshots.md) | Done |
| M0 | [Domain opens Conversations from a public configuration](m0/domain-opens-configured-conversations.md) | Done |
| M0 | [Storage gives the conversation store a backup-excluded location](m0/storage-locates-conversation-store.md) | Done |
| M0 | [The app chats through a live conversation store](m0/app-chats-through-live-conversations.md) | Done |
| M0 | [LedgerKit is green on Xcode 27.3, locally and in CI](m0/ledgerkit-verified-on-current-sdk.md) | Done |
| M0 | [A 0.1.0 store opens under the sealed-ready schema with its bytes intact](m0/migrate-plaintext-store-intact.md) | Ready |
| M0 | [A sealed store writes no conversation content in plaintext](m0/seal-content-at-rest.md) | Ready |
