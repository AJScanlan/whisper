public import FoundationModels

/// The on-device system model and the identity the event log records for
/// its replies (D-37). Inference doesn't depend on Domain, so the identity is
/// plain strings that the app turns into Domain's `ModelIdentity`.
public enum SystemModel {
    /// The model that answers: Foundation Models' on-device system model.
    public static var model: any LanguageModel { SystemLanguageModel.default }

    // These match LedgerKit's `ModelDescriptor.appleSystem`, so a reply's
    // recorded model reads the same whichever path wrote it.

    /// Who provides the model, as the event log records it.
    public static let provider = "apple"

    /// Which of the provider's models this is, as the event log records it.
    public static let name = "system"

    /// The model's version. Foundation Models doesn't publish one for the
    /// system model, so the log records none.
    public static let version: String? = nil
}
