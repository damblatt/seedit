import Foundation
import SwiftData

@Observable
@MainActor
final class TagsViewModel {
    private let modelContext: ModelContext
    var errorMessage: String?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func createTag(name: String, colorHex: String) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw SeedError.potNameEmpty }
        let tag = Tag(name: trimmed, colorHex: colorHex)
        modelContext.insert(tag)
        try modelContext.save()
    }

    func updateTag(_ tag: Tag, name: String, colorHex: String) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw SeedError.potNameEmpty }
        tag.name = trimmed
        tag.colorHex = colorHex
        try modelContext.save()
    }

    func deleteTag(_ tag: Tag) throws {
        modelContext.delete(tag)
        try modelContext.save()
    }
}
