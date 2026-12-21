import FoundationModels
import Inference
import Testing

// Acceptance check for Docs/specs/m0/app-chats-through-live-conversations.md.
@Suite
struct SystemModelTests {

    @Test func systemModelIsTheDefaultWithAppleSystemIdentity() {
        #expect(SystemModel.model is SystemLanguageModel)
        // The same identity as LedgerKit's `ModelDescriptor.appleSystem`, so a
        // reply's recorded model reads the same whichever path wrote it.
        #expect(SystemModel.provider == "apple")
        #expect(SystemModel.name == "system")
        #expect(SystemModel.version == nil)
    }
}
