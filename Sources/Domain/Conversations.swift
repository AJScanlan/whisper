internal import LedgerKit
import Observation

/// The chat API features use, through their own TCA clients (D-35): create a
/// conversation, send to it, and watch it as a stream of snapshots (D-36).
///
/// LedgerKit's store is the only state. This actor holds no conversation data
/// of its own, so dropping it and making another loses nothing.
public actor Conversations {

    private let store: ConversationStore
    private let driver: any GenerationDriving

    /// Tests reach the scripted model through this initializer.
    ///
    /// TODO(#13): a public initializer with a real store and model witness
    /// comes with part 2's live `ChatClient`.
    init(store: ConversationStore, driver: some GenerationDriving) {
        self.store = store
        self.driver = driver
    }

    /// Opens the store the configuration names and answers with its model.
    ///
    /// - Throws: if the store can't be opened.
    public init(_ configuration: Configuration) throws {
        // Red until slice B's implementation lands
        // (Docs/specs/m0/domain-opens-configured-conversations.md).
        throw NotImplemented()
    }

    /// Creates an empty conversation.
    public func createConversation() async throws -> ConversationSnapshot.ID {
        let conversation = try await store.createConversation()
        return ConversationSnapshot.ID(conversation.id.uuid)
    }

    /// Appends a user message and generates the reply.
    ///
    /// Returns once the generation ends. A generation that fails shows up as
    /// a failed message in the snapshots, not as a thrown error; this throws
    /// only when the message could not be recorded.
    public func send(_ text: String, in conversation: ConversationSnapshot.ID) async throws {
        // The outcome is deliberately dropped: every way a generation ends is
        // already a message status in the snapshots.
        _ = try await store.send(text, in: ConversationID(conversation.rawValue), using: driver)
    }

    /// The conversation's snapshots: its current state first, then one per change.
    ///
    /// The subscription is live when this returns, so a change made after
    /// the call is never missed. The stream runs until its consumer stops
    /// iterating.
    ///
    /// - Throws: LedgerKit's unknown-conversation error if it doesn't exist.
    public func snapshots(
        of conversation: ConversationSnapshot.ID
    ) async throws -> AsyncStream<ConversationSnapshot> {
        // The projection subscribes to the store before it reads, so creating
        // it here, not in the task below, is what makes the stream live on return.
        let projection = try await ConversationProjection(of: ConversationID(conversation.rawValue), in: store)
        let (stream, continuation) = AsyncStream<ConversationSnapshot>.makeStream()

        let task = Task { @MainActor in
            // The task owns the projection, which keeps it alive exactly as
            // long as someone is reading.
            for await current in Observations({ @MainActor in projection.conversation }) {
                continuation.yield(ConversationSnapshot(current))
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in task.cancel() }
        return stream
    }
}

/// Thrown by the configuration initializer until it is implemented.
struct NotImplemented: Error {}
