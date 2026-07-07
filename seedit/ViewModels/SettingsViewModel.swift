import Foundation
import SwiftData

@Observable
@MainActor
final class SettingsViewModel {
    private let budgetService: BudgetService
    private let modelContext: ModelContext

    var errorMessage: String?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.budgetService = BudgetService(modelContext: modelContext)
    }

    @discardableResult
    func ensureSettings() -> AppSettings? {
        do {
            return try budgetService.ensureAppSettingsExists()
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func update<Value>(_ keyPath: ReferenceWritableKeyPath<AppSettings, Value>, to value: Value, on settings: AppSettings) {
        settings[keyPath: keyPath] = value
        persist()
    }

    func addTier(to settings: AppSettings) {
        let sorted = settings.sortedInterestTiers
        let lower: Int
        if let last = sorted.last {
            lower = last.upperBound ?? last.lowerBound
        } else {
            lower = 0
        }
        let nextOrder = (sorted.last?.order ?? -1) + 1
        let tier = InterestTier(
            lowerBound: lower,
            upperBound: nil,
            rate: 0.01,
            order: nextOrder
        )
        modelContext.insert(tier)
        settings.interestTiers.append(tier)
        persist()
    }

    func removeTier(_ tier: InterestTier, from settings: AppSettings) {
        settings.interestTiers.removeAll { $0.persistentModelID == tier.persistentModelID }
        modelContext.delete(tier)
        normalizeTierOrder(settings: settings)
        persist()
    }

    func updateTier(_ tier: InterestTier, lowerBound: Int? = nil, upperBound: Int?? = nil, rate: Double? = nil) {
        if let lowerBound { tier.lowerBound = lowerBound }
        if let upperBound { tier.upperBound = upperBound }
        if let rate { tier.rate = rate }
        persist()
    }

    func validationIssues(for settings: AppSettings) -> [String] {
        guard settings.useTieredInterest else { return [] }
        let tiers = settings.sortedInterestTiers
        var issues: [String] = []
        for tier in tiers {
            if let upper = tier.upperBound, upper < tier.lowerBound {
                issues.append("Stufe \(tier.lowerBound)–\(upper) ungültig: Start muss ≤ Ende sein.")
            }
        }
        for (index, tier) in tiers.enumerated() {
            let end = tier.upperBound ?? Int.max
            for other in tiers.dropFirst(index + 1) {
                let otherEnd = other.upperBound ?? Int.max
                if tier.lowerBound < otherEnd && other.lowerBound < end {
                    issues.append("Stufen überschneiden sich.")
                    return issues
                }
            }
        }
        return issues
    }

    private func normalizeTierOrder(settings: AppSettings) {
        let sorted = settings.interestTiers.sorted { $0.order < $1.order }
        for (index, tier) in sorted.enumerated() {
            tier.order = index
        }
    }

    private func persist() {
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
