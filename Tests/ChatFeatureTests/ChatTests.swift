import ComposableArchitecture
import Domain
import Foundation
import Testing

@testable import ChatFeature

// Acceptance checks for Docs/specs/m0/chat-reducer-mirrors-snapshots.md.
// Every TestStore here is exhaustive, so an action, state change or effect a
// test doesn't assert fails it. Each test overrides only the ChatClient
// endpoints it expects; calling any other fails the test.
//
// Serialized, because each TestStore turns on a process-wide main serial
// executor and restores the old value when it is freed. In parallel, one test
// finishing turns it off for the rest. TCA's own waits then run as
// background-priority tasks, which a busy Mac can starve until the time limit,
// and `store.timeout` doesn't bound them. Tests in other suites still run in
// parallel with these, so a new suite that uses TestStore needs a shared
// serialized parent with this one.
@Suite(.serialized, .timeLimit(.minutes(1)))
struct ChatTests {

    @Test func taskCreatesConversationAndMirrorsSnapshots() async {
        let snapshotsRequested = LockIsolated<[ConversationSnapshot.ID]>([])
        let empty = ConversationSnapshot(id: x, messages: [])
        let streaming = ConversationSnapshot(id: x, messages: [hello, reply(.streaming, "")])
        let complete = ConversationSnapshot(id: x, messages: [hello, reply(.complete, "hi there")])

        let store = TestStore(initialState: Chat.State()) {
            Chat()
        } withDependencies: {
            $0.chatClient.createConversation = { x }
            $0.chatClient.snapshots = { conversation in
                snapshotsRequested.withValue { $0.append(conversation) }
                let (stream, continuation) = AsyncStream<ConversationSnapshot>.makeStream()
                continuation.yield(empty)
                continuation.yield(streaming)
                continuation.yield(complete)
                continuation.finish()
                return stream
            }
        }
        store.timeout = effectTimeout

        await store.send(.task)
        await store.receive(\.conversationCreated) { $0.conversation = x }
        // No closure: state starts with no messages, so mirroring the empty
        // snapshot changes nothing, and the exhaustive store checks exactly that.
        await store.receive(\.snapshotReceived)
        await store.receive(\.snapshotReceived) { $0.messages = streaming.messages }
        await store.receive(\.snapshotReceived) { $0.messages = complete.messages }

        #expect(snapshotsRequested.value == [x])
    }

    @Test func typingUpdatesDraft() async {
        // No ChatClient endpoint is overridden: typing must not reach the client.
        let store = TestStore(initialState: Chat.State()) {
            Chat()
        }

        await store.send(.draftChanged("hel")) { $0.draft = "hel" }
        await store.send(.draftChanged("hello")) { $0.draft = "hello" }
    }

    @Test func sendClearsDraftAndCallsClient() async {
        let sent = LockIsolated<[Sent]>([])
        let store = TestStore(initialState: Chat.State(conversation: x, draft: "hello")) {
            Chat()
        } withDependencies: {
            $0.chatClient.send = { text, conversation in
                sent.withValue { $0.append(Sent(text: text, conversation: conversation)) }
            }
        }
        store.timeout = effectTimeout

        await store.send(.sendButtonTapped) { $0.draft = "" }
        await store.finish()

        #expect(sent.value == [Sent(text: "hello", conversation: x)])
    }

    @Test func blankDraftSendsNothing() async {
        // No endpoint is overridden, so any call to the client fails the test.
        let store = TestStore(initialState: Chat.State(conversation: x, draft: "  \n")) {
            Chat()
        }

        await store.send(.sendButtonTapped)
    }

    @Test func failedSendRestoresDraft() async {
        struct NotRecorded: Error {}
        let store = TestStore(initialState: Chat.State(conversation: x, draft: "hello")) {
            Chat()
        } withDependencies: {
            $0.chatClient.send = { _, _ in throw NotRecorded() }
        }
        store.timeout = effectTimeout

        await store.send(.sendButtonTapped) { $0.draft = "" }
        await store.receive(\.sendFailed) { $0.draft = "hello" }
    }

    @Test func cancellingTaskEndsSubscription() async {
        let (terminations, termination) = AsyncStream<Void>.makeStream()
        let store = TestStore(initialState: Chat.State()) {
            Chat()
        } withDependencies: {
            $0.chatClient.createConversation = { x }
            $0.chatClient.snapshots = { _ in
                // Never finishes on its own: only cancellation ends it.
                let (stream, continuation) = AsyncStream<ConversationSnapshot>.makeStream()
                continuation.onTermination = { _ in termination.yield() }
                continuation.yield(ConversationSnapshot(id: x, messages: []))
                return stream
            }
        }
        store.timeout = effectTimeout

        let task = await store.send(.task)
        await store.receive(\.conversationCreated) { $0.conversation = x }
        await store.receive(\.snapshotReceived)
        await task.cancel()

        // TestStore's cancel returns before the effect has finished, so wait
        // for the stream to end. If it never does, the time limit fails the test.
        var ended = terminations.makeAsyncIterator()
        #expect(await ended.next() != nil)
    }
}

// MARK: - Fixtures

/// How long a store waits for an effect, in place of TCA's default of 1 second.
///
/// An overloaded CI runner can take over a second to run an effect that isn't
/// stuck. A passing test is no slower, because each wait ends when the effect
/// delivers. Keep this below the suite's time limit, so a stuck effect fails
/// with TCA's message naming what it waited for.
private let effectTimeout = Duration.seconds(20)

// Nonisolated, unlike the rest of this MainActor target, because the stub
// endpoints are @Sendable closures that run off the main actor.

/// The conversation every test uses.
nonisolated private let x = ConversationSnapshot.ID(UUID(0))

nonisolated private let hello = ConversationSnapshot.Message(
    id: .init(UUID(1)),
    role: .user,
    text: "hello",
    status: .complete
)

/// The assistant's reply, with the same ID at every stage of its stream.
nonisolated private func reply(
    _ status: ConversationSnapshot.Message.Status,
    _ text: String
) -> ConversationSnapshot.Message {
    ConversationSnapshot.Message(id: .init(UUID(2)), role: .assistant, text: text, status: status)
}

/// One call to `ChatClient.send`.
nonisolated private struct Sent: Equatable {
    let text: String
    let conversation: ConversationSnapshot.ID
}
