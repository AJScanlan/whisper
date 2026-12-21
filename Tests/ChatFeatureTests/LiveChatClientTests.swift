import ChatFeature
import Domain
import Testing
import Understudy

// Acceptance check for Docs/specs/m0/app-chats-through-live-conversations.md.
// A plain `import ChatFeature`, so this compiles only against what the app
// can reach: `ChatClient.live` over a real `Conversations`, LedgerKit and a
// `LanguageModelSession` playing Understudy's script (VR-1).
@Suite(.timeLimit(.minutes(1)))
struct LiveChatClientTests {

    @Test func liveClientRoundTripsAScriptedReply() async throws {
        let conversations = try Conversations(
            configuration:
                Conversations.Configuration(
                    store: .inMemory,
                    model: ScriptedLanguageModel(script: "hi there"),
                    modelIdentity: Conversations.ModelIdentity(provider: "understudy", name: "scripted")
                )
        )
        let client = ChatClient.live(conversations)

        let id = try await client.createConversation()
        let snapshots = try await client.snapshots(id)
        try await client.send("hello", id)

        // Read until the reply has ended, or the stream does, so a missing
        // reply fails the expectation rather than hanging.
        var last: ConversationSnapshot?
        for await snapshot in snapshots {
            last = snapshot
            if let reply = snapshot.messages.last, reply.role == .assistant, reply.status != .streaming {
                break
            }
        }

        let lines = last?.messages.map { "\($0.role) \($0.status): \($0.text)" }
        #expect(lines == ["user complete: hello", "assistant complete: hi there"])
    }
}
