public import FoundationModels

/// The on-device system model and the identity the event log records for
/// its replies (D-37). Inference doesn't depend on Domain, so the identity is
/// plain strings that the app turns into Domain's `ModelIdentity`.
public enum SystemModel {
    /// The model that answers: Foundation Models' on-device system model.
    public static var model: any LanguageModel { SystemLanguageModel.default }

    // Red until slice C2's implementation lands
    // (Docs/specs/m0/app-chats-through-live-conversations.md).

    /// Who provides the model, as the event log records it.
    public static let provider = ""

    /// Which of the provider's models this is, as the event log records it.
    public static let name = ""

    /// The model's version, if the provider gives one.
    public static let version: String? = "unknown"
}
