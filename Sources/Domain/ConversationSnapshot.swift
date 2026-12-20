import Foundation

/// One conversation as a feature sees it: its active path, in order (D-36).
///
/// A plain value, so it crosses actors freely and a reducer can hold it in state.
/// Domain maps it from LedgerKit's projection; no LedgerKit type appears here.
public struct ConversationSnapshot: Sendable, Equatable, Identifiable {

    /// Identifies a conversation across snapshots.
    public struct ID: Hashable, Sendable {
        /// The underlying value.
        public let rawValue: UUID

        /// Wraps a raw value.
        public init(_ rawValue: UUID) {
            self.rawValue = rawValue
        }
    }

    /// One message on the active path.
    public struct Message: Sendable, Equatable, Identifiable {

        /// Identifies a message across snapshots.
        public struct ID: Hashable, Sendable {
            /// The underlying value.
            public let rawValue: UUID

            /// Wraps a raw value.
            public init(_ rawValue: UUID) {
                self.rawValue = rawValue
            }
        }

        /// Who wrote the message.
        public enum Role: Sendable, Equatable {
            case user
            case assistant
        }

        /// Where the message's text stands. Mirrors LedgerKit's message states.
        public enum Status: Sendable, Equatable {
            /// The text is final.
            case complete
            /// A generation is still writing it; the text is the part so far.
            case streaming
            /// The generation failed; the text is what arrived before it did.
            case failed
            /// The user stopped the generation; the text is what arrived first.
            case cancelled
            /// The generation never ended, as after a crash; the text is what was saved.
            case interrupted
        }

        /// This message's identity.
        public let id: ID
        /// Who wrote it.
        public let role: Role
        /// Its text, or the part so far while it streams.
        public let text: String
        /// Where its text stands.
        public let status: Status

        /// Creates a message, as a stubbed client in a reducer test does.
        public init(id: ID, role: Role, text: String, status: Status) {
            self.id = id
            self.role = role
            self.text = text
            self.status = status
        }
    }

    /// The conversation's identity.
    public let id: ID
    /// The active path, oldest first.
    public let messages: [Message]

    /// Creates a snapshot, as a stubbed client in a reducer test does.
    public init(id: ID, messages: [Message]) {
        self.id = id
        self.messages = messages
    }
}
