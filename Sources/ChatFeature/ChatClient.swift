import ComposableArchitecture
import Domain

/// ChatFeature's way to reach conversations (D-35). Its three endpoints
/// mirror Domain's `Conversations`, and the snapshots are Domain's own types,
/// so no LedgerKit type reaches the reducer (D-36).
///
/// The test value fails any test that calls an endpoint it didn't override.
/// The live value, `live(_:)`, wraps a `Conversations` that the app's
/// composition root supplies.
@DependencyClient
nonisolated public struct ChatClient: Sendable {
    /// Creates an empty conversation.
    public var createConversation: @Sendable () async throws -> ConversationSnapshot.ID

    /// Appends a user message and generates the reply. Throws only when the
    /// message could not be recorded; a failed reply is a message status.
    public var send: @Sendable (_ text: String, _ conversation: ConversationSnapshot.ID) async throws -> Void

    /// The conversation's snapshots: its current state first, then one per change.
    public var snapshots:
        @Sendable (_ conversation: ConversationSnapshot.ID) async throws -> AsyncStream<ConversationSnapshot>
}

extension ChatClient {
    /// A client whose endpoints forward to `conversations`.
    public static func live(_ conversations: Conversations) -> ChatClient {
        ChatClient(
            createConversation: { try await conversations.createConversation() },
            send: { text, conversation in try await conversations.send(text, in: conversation) },
            snapshots: { conversation in try await conversations.snapshots(of: conversation) }
        )
    }
}

extension ChatClient: TestDependencyKey {
    public static let testValue = ChatClient()
}

// Nonisolated, unlike the rest of this MainActor module, so that
// `\.chatClient` is a Sendable key path that `@Dependency` accepts.
nonisolated extension DependencyValues {
    /// The chat client a reducer reads with `@Dependency(\.chatClient)`.
    public var chatClient: ChatClient {
        get { self[ChatClient.self] }
        set { self[ChatClient.self] = newValue }
    }
}
