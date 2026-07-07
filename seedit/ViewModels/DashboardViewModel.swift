import Foundation
import SwiftData

@Observable
@MainActor
final class DashboardViewModel {
    private let budgetService: BudgetService

    init(modelContext: ModelContext) {
        self.budgetService = BudgetService(modelContext: modelContext)
    }

    struct MonthlyContribution: Identifiable, Hashable {
        let id: PersistentIdentifier
        let potName: String
        let amount: Int
        let frequencyDisplay: String
        let monthlyEquivalent: Double
    }

    func totalBudget(pots: [Pot]) -> Int {
        budgetService.totalBudget(pots: pots)
    }

    func walletBalance(pots: [Pot]) -> Int {
        budgetService.walletPot(pots: pots)?.balance ?? 0
    }

    func boundBalance(pots: [Pot]) -> Int {
        pots.filter { !$0.isWallet }.reduce(0) { $0 + $1.balance }
    }

    func monthlyContributions(pots: [Pot]) -> [MonthlyContribution] {
        pots
            .filter { !$0.isWallet }
            .filter { ($0.savingsAmount ?? 0) > 0 && $0.savingFrequency != .none }
            .sorted { $0.createdAt < $1.createdAt }
            .map { pot in
                MonthlyContribution(
                    id: pot.persistentModelID,
                    potName: pot.name,
                    amount: pot.savingsAmount ?? 0,
                    frequencyDisplay: pot.savingFrequency.displayName,
                    monthlyEquivalent: pot.monthlySavings
                )
            }
    }

    func totalMonthlyContribution(pots: [Pot]) -> Double {
        pots
            .filter { !$0.isWallet }
            .reduce(0) { $0 + $1.monthlySavings }
    }

    func userPotsSorted(pots: [Pot]) -> [Pot] {
        pots
            .filter { !$0.isWallet }
            .sorted { $0.balance > $1.balance }
    }
}
