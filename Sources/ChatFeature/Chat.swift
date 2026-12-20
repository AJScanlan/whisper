import ComposableArchitecture
import Domain

/// The chat screen's reducer. It holds UI state only: LedgerKit owns the
/// conversation, and state mirrors the latest snapshot (D-17, D-36).
@Reducer
public struct Chat {
    @ObservableState
    public struct State: Equatable {
        /// The conversation on screen, once the task has created it.
        public var conversation: ConversationSnapshot.ID?
        /// What the user is typing.
        public var draft: String
        /// The latest snapshot's messages, in order.
        public var messages: [ConversationSnapshot.Message]

        public init(
            conversation: ConversationSnapshot.ID? = nil,
            draft: String = "",
            messages: [ConversationSnapshot.Message] = []
        ) {
            self.conversation = conversation
            self.draft = draft
            self.messages = messages
        }
    }

    public enum Action: BindableAction {
        case binding(BindingAction<State>)
        case conversationCreated(ConversationSnapshot.ID)
        case sendButtonTapped
        case sendFailed(draft: String)
        case snapshotReceived(ConversationSnapshot)
        case task
    }

    @Dependency(\.chatClient) var chatClient

    public init() {}

    public var body: some Reducer<State, Action> {
        // TODO(#13): the behaviour in Docs/specs/m0/chat-reducer-mirrors-snapshots.md.
        // Empty until then, so ChatFeatureTests fail on their assertions.
        Reduce { _, _ in .none }
    }
}
