import Foundation
import LedgerKit
import Testing
import Understudy

// Acceptance checks for Docs/specs/m0/replay-scripted-message.md, the M0 gate
// item "a test sends a message through the scripted model and replays it from
// the event log".

// Proves VR-1: a user flow runs end to end against the scripted model.
@Test func scriptedReplyIsRecorded() async throws {
    let store = try ConversationStore(persistence: .inMemory)
    let conversation = try await store.createConversation()

    let outcome = try await store.send("hello", in: conversation.id, using: scriptedDriver(replying: "hi there"))

    guard case .completed = outcome else {
        Issue.record("Expected a completed generation, got \(outcome)")
        return
    }
    let recorded = try await store.conversation(conversation.id)
    #expect(lines(of: recorded) == ["user: hello", "assistant: hi there"])
}

// Proves VR-7 for one log: a cold open folds the log back into the same
// conversation the live store returned.
@Test func replayYieldsSameConversation() async throws {
    let file = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).sqlite")
    defer { try? FileManager.default.removeItem(at: file) }
    // With no checkpoints, the second store can only rebuild the conversation
    // by replaying every event from genesis, not by loading a snapshot.
    let noSnapshots = SnapshotPolicy.refreshing(afterEachGeneration: false, orAfterEvents: .max)

    let live: Conversation
    do {
        let store = try ConversationStore(persistence: .sqlite(at: file), snapshots: noSnapshots)
        let created = try await store.createConversation()
        _ = try await store.send("hello", in: created.id, using: scriptedDriver(replying: "hi there"))
        live = try await store.conversation(created.id)
    }

    let reopened = try ConversationStore(persistence: .sqlite(at: file), snapshots: noSnapshots)
    let replayed = try await reopened.conversation(live.id)

    #expect(replayed == live)
    #expect(replayed.diagnostics.isEmpty)
    #expect(lines(of: replayed) == ["user: hello", "assistant: hi there"])
}

/// A driver whose model plays one scripted reply.
private func scriptedDriver(replying reply: Script) -> GenerationDriver {
    GenerationDriver(
        model: ScriptedLanguageModel(script: reply),
        descriptor: ModelDescriptor(provider: "understudy", model: "scripted")
    )
}

/// The active path as "role: text" lines. A message that isn't complete shows
/// its state instead, so a failure message says what went wrong.
private func lines(of conversation: Conversation) -> [String] {
    conversation.activeMessages.map { message in
        switch message.state {
        case .complete(let content): "\(message.role): \(content.text)"
        default: "\(message.role): \(message.state)"
        }
    }
}
