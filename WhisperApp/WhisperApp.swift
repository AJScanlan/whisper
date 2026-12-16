import ChatFeature
import SwiftUI

/// The composition root. It will wire Storage and the live Inference and
/// ModelDelivery witnesses into Domain; for now it shows the chat placeholder.
@main
struct WhisperApp: App {
    var body: some Scene {
        WindowGroup {
            ChatView()
        }
    }
}
