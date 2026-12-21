import Domain
import Foundation
import LedgerKit
import Testing
import Understudy

// Acceptance checks for Docs/specs/m0/domain-opens-configured-conversations.md.
// A plain `import Domain`, not `@testable`, so this file compiles only against
// Domain's public API, which is what the app will have.
@Suite(.timeLimit(.minutes(1)))
struct ConfigurationTests {

    @Test func inMemoryConfigurationReplies() async throws {
        let chat = try Conversations(configuration: configuration(store: .inMemory))
        let id = try await chat.createConversation()

        try await chat.send("hello", in: id)
        let current = try #require(await chat.snapshots(of: id).first { _ in true })

        #expect(lines(of: current) == ["user complete: hello", "assistant complete: hi there"])
    }

    @Test func fileConfigurationPersistsAcrossInstances() async throws {
        let url = try temporaryStoreURL()
        defer { removeStore(at: url) }

        let id = try await sendHello(toStoreAt: url)
        let reopened = try Conversations(configuration: configuration(store: .file(url)))
        let current = try #require(await reopened.snapshots(of: id).first { _ in true })

        #expect(lines(of: current) == ["user complete: hello", "assistant complete: hi there"])
    }

    @Test func replyRecordsModelIdentity() async throws {
        let url = try temporaryStoreURL()
        defer { removeStore(at: url) }

        let id = try await sendHello(toStoreAt: url)
        // Read the log through LedgerKit itself: Domain's snapshots don't
        // carry the model, and the log is the record that counts.
        let store = try ConversationStore(persistence: .sqlite(at: url))
        let conversation = try await store.conversation(ConversationID(id.rawValue))
        let reply = try #require(conversation.activePath.last.flatMap { conversation.messages[$0] })

        #expect(reply.role == .assistant)
        #expect(reply.model == ModelDescriptor(provider: "understudy", model: "scripted", version: "1"))
    }
}

/// A configuration whose model always replies "hi there".
private func configuration(store: Conversations.StoreLocation) -> Conversations.Configuration {
    Conversations.Configuration(
        store: store,
        model: ScriptedLanguageModel(script: "hi there"),
        modelIdentity: Conversations.ModelIdentity(provider: "understudy", name: "scripted", version: "1")
    )
}

/// Sends "hello" to a new conversation in the file store at `url`, waits for
/// the reply, and releases that `Conversations` before returning.
private func sendHello(toStoreAt url: URL) async throws -> ConversationSnapshot.ID {
    let chat = try Conversations(configuration: configuration(store: .file(url)))
    let id = try await chat.createConversation()
    // `send` returns once the generation has ended.
    try await chat.send("hello", in: id)
    return id
}

/// A store file in a new, empty temporary directory.
private func temporaryStoreURL() throws -> URL {
    let directory = URL.temporaryDirectory.appending(path: "ConfigurationTests-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory.appending(path: "store.sqlite")
}

private func removeStore(at url: URL) {
    try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
}

/// The active path as "role status: text" lines, so a failure says what was there.
private func lines(of snapshot: ConversationSnapshot) -> [String] {
    snapshot.messages.map { "\($0.role) \($0.status): \($0.text)" }
}
