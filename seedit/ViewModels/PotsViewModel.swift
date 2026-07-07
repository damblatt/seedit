import Foundation
import SwiftData

@Observable
@MainActor
final class PotsViewModel {
    private let budgetService: BudgetService

    init(modelContext: ModelContext) {
        self.budgetService = BudgetService(modelContext: modelContext)
    }

    func walletPot(pots: [Pot]) -> Pot? {
        budgetService.walletPot(pots: pots)
    }

    func userPots(pots: [Pot]) -> [Pot] {
        pots
            .filter { !$0.isWallet }
            .sorted { $0.createdAt < $1.createdAt }
    }
}
