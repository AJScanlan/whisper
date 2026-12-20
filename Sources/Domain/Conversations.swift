internal import LedgerKit

/// The chat API features use, through their own TCA clients (D-35): create a
/// conversation, send to it, and watch it as a stream of snapshots (D-36).
///
/// TODO(#13): stub. Every method fails until the implementation lands against
/// Docs/specs/m0/domain-streams-conversation-snapshots.md.
public actor Conversations {

    private let store: ConversationStore
    private let driver: any GenerationDriving

    /// Tests reach the scripted model through this initializer. A public one,
    /// with a real store and model witness, comes with part 2 of #13.
    init(store: ConversationStore, driver: some GenerationDriving) {
        self.store = store
        self.driver = driver
    }

    /// Creates an empty conversation.
    public func createConversation() async throws -> ConversationSnapshot.ID {
        throw NotImplemented()
    }

    /// Appends a user message and generates the reply.
    ///
    /// Returns once the generation ends. A generation that fails shows up as
    /// a failed message in the snapshots, not as a thrown error; this throws
    /// only when the message could not be recorded.
    public func send(_ text: String, in conversation: ConversationSnapshot.ID) async throws {
        throw NotImplemented()
    }

    /// The conversation's snapshots: its current state first, then one per change.
    ///
    /// The subscription is live when this returns, so a change made after
    /// the call is never missed.
    public func snapshots(of conversation: ConversationSnapshot.ID) async throws -> AsyncStream<ConversationSnapshot> {
        AsyncStream { $0.finish() }
    }
}

/// Thrown by the stubs above until they are implemented.
struct NotImplemented: Error {}
