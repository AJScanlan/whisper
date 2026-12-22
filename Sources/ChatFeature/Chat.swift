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

        /// Creates the chat screen's state.
        ///
        /// The defaults describe a screen whose task hasn't run yet: no
        /// conversation, an empty draft and no messages.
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

    /// What the user does on the chat screen, and what its effects report back.
    public enum Action {
        /// The task created the conversation with this ID.
        case conversationCreated(ConversationSnapshot.ID)
        /// The user edited the draft, which now holds this text.
        case draftChanged(String)
        case sendButtonTapped
        /// The message wasn't recorded, so its text goes back to the draft.
        case sendFailed(draft: String)
        /// The conversation's snapshot: its current state first, then one per change.
        case snapshotReceived(ConversationSnapshot)
        /// The screen appeared.
        ///
        /// Creates a conversation and follows its snapshots until the effect is
        /// cancelled. Send it from the view's `task` modifier and await
        /// `finish()`, so the subscription ends with the screen.
        case task
    }

    @Dependency(\.chatClient) var chatClient

    /// Creates the reducer.
    ///
    /// Its store must supply the `chatClient` dependency, for example with
    /// ``ChatClient/live(_:)``. There is no live default.
    public init() {}

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .conversationCreated(let conversation):
                state.conversation = conversation
                return .none

            case .draftChanged(let draft):
                state.draft = draft
                return .none

            case .sendButtonTapped:
                guard
                    let conversation = state.conversation,
                    !state.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                else { return .none }
                let text = state.draft
                state.draft = ""
                return .run { [chatClient] send in
                    // A send throws only when the message wasn't recorded, so
                    // the words go back to the draft instead of being lost.
                    do {
                        try await chatClient.send(text, conversation)
                    } catch {
                        await send(.sendFailed(draft: text))
                    }
                }

            case .sendFailed(let draft):
                state.draft = draft
                return .none

            case .snapshotReceived(let snapshot):
                state.messages = snapshot.messages
                return .none

            case .task:
                // One effect for the whole screen's life: cancelling the
                // view's task ends the snapshot subscription with it.
                return .run { [chatClient] send in
                    let conversation = try await chatClient.createConversation()
                    await send(.conversationCreated(conversation))
                    for await snapshot in try await chatClient.snapshots(conversation) {
                        await send(.snapshotReceived(snapshot))
                    }
                }
            }
        }
    }
}
