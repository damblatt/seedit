import Foundation
import SwiftData

@Model
final class Pot {
    var name: String = ""
    var balance: Int = 0
    var savingFrequency: SavingFrequency = SavingFrequency.none
    var savingsAmount: Int?
    var targetAmount: Int?
    var createdAt: Date = Date.distantPast
    var updatedAt: Date = Date.distantPast
    var isWallet: Bool = false

    @Relationship(deleteRule: .nullify)
    var tags: [Tag] = []

    @Relationship(deleteRule: .nullify, inverse: \Transaction.sourcePot)
    var outgoingTransactions: [Transaction] = []

    @Relationship(deleteRule: .nullify, inverse: \Transaction.targetPot)
    var incomingTransactions: [Transaction] = []

    init(
        name: String,
        balance: Int = 0,
        savingFrequency: SavingFrequency = .none,
        savingsAmount: Int? = nil,
        targetAmount: Int? = nil,
        tags: [Tag] = [],
        isWallet: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.name = name
        self.balance = balance
        self.savingFrequency = savingFrequency
        self.savingsAmount = savingsAmount
        self.targetAmount = targetAmount
        self.tags = tags
        self.isWallet = isWallet
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var isEvergrowing: Bool {
        targetAmount == nil
    }

    var progress: Double? {
        guard let target = targetAmount, target > 0 else { return nil }
        let ratio = Double(balance) / Double(target)
        return min(max(ratio, 0), 1)
    }

    var monthlySavings: Double {
        guard let amount = savingsAmount else { return 0 }
        return Double(amount) * savingFrequency.perMonthMultiplier
    }

    var remainingToTarget: Int? {
        guard let target = targetAmount else { return nil }
        return max(target - balance, 0)
    }

    var monthsToTarget: Double? {
        guard let remaining = remainingToTarget, remaining > 0 else { return nil }
        let monthly = monthlySavings
        guard monthly > 0 else { return nil }
        return Double(remaining) / monthly
    }
}
