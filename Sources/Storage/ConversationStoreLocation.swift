import Foundation

/// Where the conversation store lives on disk (D-37).
///
/// Storage owns this so that the store's backup exclusion (SP-2, D-15) is
/// applied in one place, before anything opens the store.
public enum ConversationStoreLocation {

    /// Prepares the store's directory and returns the store's file URL,
    /// `store.sqlite` inside a `Conversations` directory under `base`.
    ///
    /// Creates the directory if it is missing and marks it excluded from
    /// backups, every time, so an exclusion lost in a copy or restore comes
    /// back. Doesn't create the database file: LedgerKit opens it.
    ///
    /// - Parameter base: The directory to put the store under. The app's
    ///   Application Support unless a test passes another.
    /// - Returns: The file URL for LedgerKit to open.
    /// - Throws: if the directory can't be created or excluded.
    public static func prepareURL(under base: URL = .applicationSupportDirectory) throws -> URL {
        var directory = base.appending(path: "Conversations", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)

        return directory.appending(path: "store.sqlite", directoryHint: .notDirectory)
    }
}
