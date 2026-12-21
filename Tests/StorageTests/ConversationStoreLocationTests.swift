import Foundation
import Storage
import Testing

// Acceptance checks for Docs/specs/m0/storage-locates-conversation-store.md.
// Each test works in its own temporary base directory, except the one that
// checks the default base.
struct ConversationStoreLocationTests {

    @Test func storeURLIsInsideConversationsDirectory() throws {
        let base = try temporaryBase()
        defer { remove(base) }

        let url = try ConversationStoreLocation.prepareURL(under: base)

        #expect(path(url) == path(base.appending(path: "Conversations").appending(path: "store.sqlite")))
        #expect(isDirectory(url.deletingLastPathComponent()))
        #expect(!FileManager.default.fileExists(atPath: url.path(percentEncoded: false)))
    }

    // T1, A4: the store must not reach an iCloud Backup.
    @Test func storeDirectoryIsExcludedFromBackup() throws {
        let base = try temporaryBase()
        defer { remove(base) }

        let url = try ConversationStoreLocation.prepareURL(under: base)

        #expect(try isExcludedFromBackup(url.deletingLastPathComponent()))
    }

    @Test func askingAgainIsStableAndReexcludes() throws {
        let base = try temporaryBase()
        defer { remove(base) }
        let first = try ConversationStoreLocation.prepareURL(under: base)
        var directory = first.deletingLastPathComponent()
        var values = URLResourceValues()
        values.isExcludedFromBackup = false
        try directory.setResourceValues(values)
        // Precondition: the exclusion really is gone before asking again.
        try #require(try !isExcludedFromBackup(directory))

        let second = try ConversationStoreLocation.prepareURL(under: base)

        #expect(second == first)
        #expect(try isExcludedFromBackup(directory))
    }

    @Test func defaultBaseIsApplicationSupport() throws {
        let url = try ConversationStoreLocation.prepareURL()

        let expected = URL.applicationSupportDirectory.appending(path: "Conversations")
        #expect(path(url.deletingLastPathComponent()) == path(expected))
    }
}

/// A new, empty directory to use as the base.
private func temporaryBase() throws -> URL {
    let base = URL.temporaryDirectory.appending(path: "StorageTests-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
    return base
}

private func remove(_ base: URL) {
    try? FileManager.default.removeItem(at: base)
}

/// The file path without a trailing slash, so a directory URL compares equal
/// however it was built.
private func path(_ url: URL) -> String {
    let path = url.standardizedFileURL.path(percentEncoded: false)
    return path.hasSuffix("/") ? String(path.dropLast()) : path
}

private func isDirectory(_ url: URL) -> Bool {
    var isDirectory: ObjCBool = false
    return FileManager.default.fileExists(atPath: url.path(percentEncoded: false), isDirectory: &isDirectory)
        && isDirectory.boolValue
}

/// Reads the flag from disk, not from a cached `URL`.
private func isExcludedFromBackup(_ url: URL) throws -> Bool {
    var fresh = url
    fresh.removeAllCachedResourceValues()
    return try fresh.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true
}
