import Foundation
import SwiftData

@Observable
@MainActor
final class PotFormViewModel {
    enum Mode: Equatable {
        case create
        case edit(Pot)
    }

    var name: String
    var selectedTagIDs: Set<PersistentIdentifier>
    var hasTarget: Bool
    var targetAmountText: String
    var hasSavingsRate: Bool
    var savingsAmountText: String
    var frequency: SavingFrequency

    var errorMessage: String?

    private let mode: Mode
    private let modelContext: ModelContext

    init(mode: Mode, modelContext: ModelContext) {
        self.mode = mode
        self.modelContext = modelContext

        switch mode {
        case .create:
            self.name = ""
            self.selectedTagIDs = []
            self.hasTarget = false
            self.targetAmountText = ""
            self.hasSavingsRate = false
            self.savingsAmountText = ""
            self.frequency = .monthly
        case .edit(let pot):
            self.name = pot.name
            self.selectedTagIDs = Set(pot.tags.map(\.persistentModelID))
            self.hasTarget = pot.targetAmount != nil
            self.targetAmountText = pot.targetAmount.map(String.init) ?? ""
            self.hasSavingsRate = pot.savingsAmount != nil
            self.savingsAmountText = pot.savingsAmount.map(String.init) ?? ""
            self.frequency = pot.savingFrequency == .none ? .monthly : pot.savingFrequency
        }
    }

    var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var showsFrequencyPicker: Bool {
        hasSavingsRate && (Int(savingsAmountText) ?? 0) > 0
    }

    func toggleTag(_ tag: Tag) {
        if selectedTagIDs.contains(tag.persistentModelID) {
            selectedTagIDs.remove(tag.persistentModelID)
        } else {
            selectedTagIDs.insert(tag.persistentModelID)
        }
    }

    func save(allTags: [Tag]) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw SeedError.potNameEmpty }

        let targetAmount = hasTarget ? Int(targetAmountText) : nil
        let savingsAmount = hasSavingsRate ? Int(savingsAmountText) : nil
        let effectiveFrequency: SavingFrequency = {
            guard let value = savingsAmount, value > 0 else { return .none }
            return frequency
        }()
        let effectiveSavingsAmount: Int? = effectiveFrequency == .none ? nil : savingsAmount
        let selectedTags = allTags.filter { selectedTagIDs.contains($0.persistentModelID) }

        switch mode {
        case .create:
            let pot = Pot(
                name: trimmed,
                savingFrequency: effectiveFrequency,
                savingsAmount: effectiveSavingsAmount,
                targetAmount: targetAmount,
                tags: selectedTags
            )
            modelContext.insert(pot)
        case .edit(let pot):
            pot.name = trimmed
            pot.savingFrequency = effectiveFrequency
            pot.savingsAmount = effectiveSavingsAmount
            pot.targetAmount = targetAmount
            pot.tags = selectedTags
            pot.updatedAt = .now
        }
        try modelContext.save()
    }

    func delete() throws {
        guard case .edit(let pot) = mode else { return }
        guard !pot.isWallet else { return }
        modelContext.delete(pot)
        try modelContext.save()
    }
}
