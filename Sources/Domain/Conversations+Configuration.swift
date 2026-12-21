import Foundation
public import FoundationModels
internal import LedgerKit

extension Conversations {

    /// What the app hands Domain to build a live `Conversations` (D-37).
    ///
    /// Domain owns this type so that no LedgerKit type reaches a public
    /// signature (D-36). Storage supplies the store's location, Inference
    /// supplies the model, and WhisperApp wires them together.
    public struct Configuration: Sendable {

        /// Where the conversation store lives.
        public var store: StoreLocation

        /// The model that writes replies, through Foundation Models' own
        /// protocol (D-11).
        public var model: any LanguageModel

        /// Which model this is, recorded with every reply it writes.
        public var modelIdentity: ModelIdentity

        /// Creates a configuration from the store, the model and its identity.
        public init(store: StoreLocation, model: any LanguageModel, modelIdentity: ModelIdentity) {
            self.store = store
            self.model = model
            self.modelIdentity = modelIdentity
        }
    }

    /// Where the conversation store lives.
    public enum StoreLocation: Sendable, Equatable {
        /// A database file at this URL. The caller chooses the directory and
        /// its file protection; Domain only opens the file.
        case file(URL)
        /// Nothing written to disk, for previews and tests.
        case inMemory
    }

    /// Which model wrote a reply, as the event log records it.
    public struct ModelIdentity: Sendable, Equatable {
        /// Who provides the model, such as "apple".
        public var provider: String
        /// The model's name within that provider.
        public var name: String
        /// The model's version, or nil when the provider doesn't report one.
        public var version: String?

        /// Creates an identity; `version` is nil when the provider reports none.
        public init(provider: String, name: String, version: String? = nil) {
            self.provider = provider
            self.name = name
            self.version = version
        }
    }
}

// Domain's mirrors of the two LedgerKit types the configuration stands in
// for (ADR-013). A field LedgerKit adds to either needs a matching change here.

extension PersistenceConfiguration {
    init(_ location: Conversations.StoreLocation) {
        switch location {
        case .file(let url): self = .sqlite(at: url)
        case .inMemory: self = .inMemory
        }
    }
}

extension ModelDescriptor {
    init(_ identity: Conversations.ModelIdentity) {
        self.init(provider: identity.provider, model: identity.name, version: identity.version)
    }
}
