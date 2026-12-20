import LedgerKit
import Testing
import Understudy

@testable import Domain

// Acceptance checks for Docs/specs/m0/domain-streams-conversation-snapshots.md.
// Every wait below ends on a snapshot or a cue, never a sleep. The time limit
// turns a snapshot that never arrives into a failure instead of a hang.
@Suite(.timeLimit(.minutes(1)))
struct ConversationSnapshotTests {

    @Test func newConversationSnapshotIsEmpty() async throws {
        let chat = try conversations(script: "unused")
        let id = try await chat.createConversation()

        let first = try #require(await chat.snapshots(of: id).first { _ in true })

        #expect(first.id == id)
        #expect(first.messages.isEmpty)
    }

    // Proves VR-1 through Domain's own API.
    @Test func sendStreamsToCompletedReply() async throws {
        let chat = try conversations(script: "hi there")
        let id = try await chat.createConversation()
        var snapshots = try await chat.snapshots(of: id).makeAsyncIterator()

        try await chat.send("hello", in: id)
        let seen = await collect(&snapshots) { $0.messages.last?.isFinishedReply == true }

        let last = try #require(seen.last)
        #expect(lines(of: last) == ["user complete: hello", "assistant complete: hi there"])
        let broken: [ConversationSnapshot.Message.Status] = [.failed, .cancelled, .interrupted]
        #expect(!seen.flatMap(\.messages).contains { broken.contains($0.status) })
    }

    // FR-1: a reply still being written is visible as it streams. This one
    // uses `SteppedDriver`, not `ScriptedLanguageModel`: through a real session,
    // Foundation Models may not hand out "hi" while the model is parked.
    @Test func streamingReplyShowsPartialText() async throws {
        let gate = Gate()
        let chat = Conversations(
            store: try ConversationStore(persistence: .inMemory),
            driver: SteppedDriver([.delta("hi"), .park(gate), .delta(" there")])
        )
        let id = try await chat.createConversation()
        var snapshots = try await chat.snapshots(of: id).makeAsyncIterator()

        async let sent: Void = chat.send("hello", in: id)
        await gate.reached()
        // The driver is parked after "hi", so the first assistant snapshot with
        // text can only be the partial "hi". Earlier ones may show the reply
        // streaming with no text yet, which is a real state, not a failure.
        let partial = await collect(&snapshots) {
            $0.messages.last?.role == .assistant && $0.messages.last?.text.isEmpty == false
        }.last
        #expect(partial.map(lines(of:)) == ["user complete: hello", "assistant streaming: hi"])

        await gate.open()
        try await sent
        let finished = await collect(&snapshots) { $0.messages.last?.isFinishedReply == true }.last
        #expect(finished.map(lines(of:)) == ["user complete: hello", "assistant complete: hi there"])
    }

    @Test func failedReplyIsFailed() async throws {
        let chat = try conversations(script: [.fail(ScriptedFailure())])
        let id = try await chat.createConversation()
        var snapshots = try await chat.snapshots(of: id).makeAsyncIterator()

        try await chat.send("hello", in: id)
        let ended = await collect(&snapshots) { $0.messages.last?.hasEndedReply == true }.last

        #expect(ended?.messages.last?.status == .failed)
    }
}

/// Domain's chat API over an in-memory store and a model that plays `script`.
private func conversations(script: Script) throws -> Conversations {
    Conversations(
        store: try ConversationStore(persistence: .inMemory),
        driver: GenerationDriver(
            model: ScriptedLanguageModel(script: script),
            descriptor: ModelDescriptor(provider: "understudy", model: "scripted")
        )
    )
}

/// Reads snapshots up to and including the first that satisfies `stop`, or
/// until the stream ends. The caller checks the last one, so a stream that
/// ends early fails an assertion rather than hanging.
private func collect(
    _ snapshots: inout AsyncStream<ConversationSnapshot>.Iterator,
    until stop: (ConversationSnapshot) -> Bool
) async -> [ConversationSnapshot] {
    var seen: [ConversationSnapshot] = []
    while let snapshot = await snapshots.next(isolation: #isolation) {
        seen.append(snapshot)
        if stop(snapshot) { break }
    }
    return seen
}

/// The active path as "role status: text" lines, so a failure says what was there.
private func lines(of snapshot: ConversationSnapshot) -> [String] {
    snapshot.messages.map { "\($0.role) \($0.status): \($0.text)" }
}

/// An error for a script to fail with.
private struct ScriptedFailure: Error {}

extension ConversationSnapshot.Message {
    /// An assistant message whose text is final.
    fileprivate var isFinishedReply: Bool {
        role == .assistant && status == .complete
    }

    /// An assistant message that is no longer streaming, however it ended.
    fileprivate var hasEndedReply: Bool {
        role == .assistant && status != .streaming
    }
}
