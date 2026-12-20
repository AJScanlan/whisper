internal import LedgerKit

// The one place LedgerKit's read model becomes Domain's (D-36). Internal, so
// no LedgerKit type leaks through a public initializer.

extension ConversationSnapshot {
    /// The active path of `conversation`, as features see it.
    init(_ conversation: Conversation) {
        self.init(
            id: ID(conversation.id.uuid),
            messages: conversation.activeMessages.map(Message.init)
        )
    }
}

extension ConversationSnapshot.Message {
    /// One message, with its state flattened to text and a status.
    ///
    /// An exhaustive switch on purpose: when LedgerKit adds a state, this stops
    /// compiling instead of mapping it to something plausible.
    init(_ message: LedgerKit.Message) {
        let text: String
        let status: Status
        switch message.state {
        case .complete(let content):
            (text, status) = (content.text, .complete)
        case .streaming(let partial):
            (text, status) = (partial, .streaming)
        case .failed(let partial, _, _):
            (text, status) = (partial, .failed)
        case .cancelled(let partial):
            (text, status) = (partial, .cancelled)
        case .interrupted(let partial):
            (text, status) = (partial, .interrupted)
        }
        self.init(id: ID(message.id.uuid), role: Role(message.role), text: text, status: status)
    }
}

extension ConversationSnapshot.Message.Role {
    init(_ role: LedgerKit.Role) {
        switch role {
        case .user: self = .user
        case .assistant: self = .assistant
        }
    }
}
