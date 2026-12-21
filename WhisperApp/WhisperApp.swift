import ChatFeature
import Domain
import Inference
import Storage
import SwiftUI

/// The composition root. It opens the conversation store where Storage puts
/// it, answers with Inference's system model, and hands the result to the
/// chat screen (D-37).
@main
struct WhisperApp: App {
    /// Nil when the store couldn't be opened. The error is dropped rather than
    /// logged, since nothing about it may carry conversation content.
    private let conversations = try? Self.openConversations()

    var body: some Scene {
        WindowGroup {
            if let conversations {
                ChatView(conversations: conversations)
            } else {
                ChatUnavailableView()
            }
        }
    }

    private static func openConversations() throws -> Conversations {
        try Conversations(
            configuration: Conversations.Configuration(
                store: .file(ConversationStoreLocation.prepareURL()),
                model: SystemModel.model,
                modelIdentity: Conversations.ModelIdentity(
                    provider: SystemModel.provider,
                    name: SystemModel.name,
                    version: SystemModel.version
                )
            )
        )
    }
}
