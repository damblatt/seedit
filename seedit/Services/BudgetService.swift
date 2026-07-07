import Foundation
import SwiftData

@MainActor
final class BudgetService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func totalBudget(pots: [Pot]) -> Int {
        pots.reduce(0) { $0 + $1.balance }
    }

    func walletPot(pots: [Pot]) -> Pot? {
        pots.first(where: { $0.isWallet })
    }

    @discardableResult
    func ensureWalletExists() throws -> Pot {
        let descriptor = FetchDescriptor<Pot>(
            predicate: #Predicate { $0.isWallet == true }
        )
        let existing = try modelContext.fetch(descriptor)
        if let wallet = existing.first {
            return wallet
        }
        let wallet = Pot(
            name: "Wallet",
            balance: 0,
            savingFrequency: .none,
            isWallet: true
        )
        modelContext.insert(wallet)
        try modelContext.save()
        return wallet
    }

    @discardableResult
    func ensureAppSettingsExists() throws -> AppSettings {
        let descriptor = FetchDescriptor<AppSettings>()
        let existing = try modelContext.fetch(descriptor)
        let settings: AppSettings
        if let existingSettings = existing.first {
            settings = existingSettings
        } else {
            settings = AppSettings()
            modelContext.insert(settings)
        }
        if settings.interestTargetPot == nil {
            settings.interestTargetPot = try ensureWalletExists()
        }
        try modelContext.save()
        return settings
    }
}
