import Foundation
import Testing

@testable import VoiceInk

/// The "Punctuation only" template exists for small local models that over-edit under the
/// system instructions, so it must stay free of them and keep its word-preserving rule.
struct PromptTemplatesTests {
    @Test func templateIdsAreUnique() {
        let ids = PromptTemplates.all.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func punctuationOnlyKeepsItsWordPreservingRule() throws {
        let template = try #require(PromptTemplates.all.first { $0.id == PromptTemplates.punctuationOnlyPromptId })
        let prompt = template.toCustomPrompt(id: template.id)
        #expect(template.title == "Punctuation only")
        // Prompts are self-contained now: what the model reads is the prompt with its
        // placeholders named as the tags the user message carries, and no general rules.
        #expect(prompt.variables == [.transcript])
        let rendered = PromptVariable.referencingTags(in: prompt.promptText)
        #expect(rendered.contains("<TRANSCRIPT>"))
        #expect(rendered.contains("Never add, remove, replace, reorder or translate words"))
    }
}
