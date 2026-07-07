import Foundation
import SwiftData

@Observable
@MainActor
final class TransactionFormViewModel {
    var type: TransactionType
    var amountText: String = ""
    var note: String = ""
    var sourcePot: Pot?
    var targetPot: Pot?
    var errorMessage: String?

    private let transactionService: TransactionService

    init(
        modelContext: ModelContext,
        initialType: TransactionType,
        sourcePot: Pot? = nil,
        targetPot: Pot? = nil
    ) {
        self.transactionService = TransactionService(modelContext: modelContext)
        self.type = initialType
        self.sourcePot = sourcePot
        self.targetPot = targetPot
    }

    var amount: Int? {
        Int(amountText.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    var canSubmit: Bool {
        guard let amount, amount > 0 else { return false }
        switch type {
        case .deposit:
            return targetPot != nil
        case .withdraw:
            return sourcePot != nil
        case .transfer:
            guard let s = sourcePot, let t = targetPot else { return false }
            return s.persistentModelID != t.persistentModelID
        }
    }

    func submit() throws {
        guard let amount else { throw SeedError.nonPositiveAmount }
        let noteValue = note.isEmpty ? nil : note
        switch type {
        case .deposit:
            guard let target = targetPot else { throw SeedError.walletNotFound }
            try transactionService.deposit(into: target, amount: amount, note: noteValue)
        case .withdraw:
            guard let source = sourcePot else { throw SeedError.walletNotFound }
            try transactionService.withdraw(from: source, amount: amount, note: noteValue)
        case .transfer:
            guard let source = sourcePot, let target = targetPot else {
                throw SeedError.walletNotFound
            }
            try transactionService.transfer(amount: amount, from: source, to: target, note: noteValue)
        }
    }
}
