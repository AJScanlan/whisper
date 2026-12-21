import ComposableArchitecture
import DesignSystem
import Domain
import SwiftUI

/// The chat screen: the conversation's messages, a draft field and Send.
/// Just enough to show the live wiring; the real transcript comes with FR-1.
///
/// It owns its store, so the app hands it a `Conversations` and never needs
/// to import TCA (D-37 widens the app's imports to Domain, Storage and
/// Inference only).
public struct ChatView: View {
    @State private var store: StoreOf<Chat>

    /// A chat screen whose client talks to `conversations`.
    public init(conversations: Conversations) {
        _store = State(
            initialValue: Store(initialState: Chat.State()) {
                Chat()
            } withDependencies: {
                $0.chatClient = .live(conversations)
            }
        )
    }

    public var body: some View {
        VStack {
            List(store.messages) { message in
                Text(message.text)
            }
            HStack {
                TextField("Message", text: $store.draft.sending(\.draftChanged))
                    .textFieldStyle(.roundedBorder)
                Button("Send") {
                    store.send(.sendButtonTapped)
                }
            }
            .padding()
        }
        .task { await store.send(.task).finish() }
    }
}

/// Shown in place of the chat screen when Whisper can't open its
/// conversations. It names no cause, so no error text reaches the screen.
public struct ChatUnavailableView: View {
    /// Creates the view.
    public init() {}

    public var body: some View {
        PlaceholderView(title: "Whisper couldn't open its conversations")
    }
}
