import Foundation

public enum BudgetError: Error, Equatable {
    case tokenizerUnavailable
    case messageTooLarge(id: UUID, tokens: Int)
}

public struct TokenCount: Sendable, Equatable, Comparable {
    public var value: Int

    public init(_ value: Int) {
        self.value = value
    }

    public static func < (lhs: TokenCount, rhs: TokenCount) -> Bool {
        lhs.value < rhs.value
    }
}

public struct BudgetedMessage: Sendable, Equatable, Identifiable {
    public enum Role: Sendable {
        case system
        case user
        case assistant
    }

    public let id: UUID
    public let role: Role
    public let text: String

    public init(id: UUID = UUID(), role: Role, text: String) {
        self.id = id
        self.role = role
        self.text = text
    }
}

public struct ContextBudgeter: Sendable {
    public let limit: TokenCount
    public let reservedForReply: TokenCount
    private let tokenizer: @Sendable (String) throws -> Int

    public init(
        limit: TokenCount,
        reservedForReply: TokenCount = TokenCount(512),
        tokenizer: @escaping @Sendable (String) throws -> Int
    ) {
        precondition(reservedForReply < limit)
        self.limit = limit
        self.reservedForReply = reservedForReply
        self.tokenizer = tokenizer
    }

    public var available: TokenCount {
        TokenCount(limit.value - reservedForReply.value)
    }

    public func fit(_ messages: [BudgetedMessage]) throws -> [BudgetedMessage] {
        var used = 0
        var kept: [BudgetedMessage] = []
        for message in messages.reversed() {
            let cost = try tokenizer(message.text) + Self.perMessageOverhead
            if used + cost > available.value {
                if kept.isEmpty {
                    throw BudgetError.messageTooLarge(id: message.id, tokens: cost)
                }
                break
            }
            used += cost
            kept.append(message)
        }
        return kept
    }

    static let perMessageOverhead = 4
}
