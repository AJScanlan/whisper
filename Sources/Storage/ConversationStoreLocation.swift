import Foundation

/// Where the conversation store lives on disk (D-37).
///
/// Storage owns this so that the store's backup exclusion (SP-2, D-15) is
/// applied in one place, before anything opens the store.
public enum ConversationStoreLocation {

    /// The store's file URL, `store.sqlite` inside a `Conversations` directory
    /// under `base`.
    ///
    /// Creates the directory if it is missing and marks it excluded from
    /// backups, every time, so an exclusion lost in a copy or restore comes
    /// back. Doesn't create the database file: LedgerKit opens it.
    ///
    /// - Parameter base: The directory to put the store under. The app's
    ///   Application Support unless a test passes another.
    /// - Throws: if the directory can't be created or excluded.
    public static func url(under base: URL = .applicationSupportDirectory) throws -> URL {
        // Red until slice C1's implementation lands
        // (Docs/specs/m0/storage-locates-conversation-store.md).
        throw NotImplemented()
    }
}

/// Thrown by `url(under:)` until it is implemented.
struct NotImplemented: Error {}
