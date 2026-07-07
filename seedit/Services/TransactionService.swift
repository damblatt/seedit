import Foundation
import SwiftData

@MainActor
final class TransactionService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func deposit(into pot: Pot, amount: Int, note: String? = nil) throws {
        try validatePositive(amount)
        pot.balance += amount
        pot.updatedAt = .now
        let transaction = Transaction(
            amount: amount,
            type: .deposit,
            sourcePot: nil,
            targetPot: pot,
            note: trimmedNote(note)
        )
        modelContext.insert(transaction)
        try modelContext.save()
    }

    func withdraw(from pot: Pot, amount: Int, note: String? = nil) throws {
        try validatePositive(amount)
        guard pot.balance >= amount else {
            throw SeedError.insufficientBalance
        }
        pot.balance -= amount
        pot.updatedAt = .now
        let transaction = Transaction(
            amount: amount,
            type: .withdraw,
            sourcePot: pot,
            targetPot: nil,
            note: trimmedNote(note)
        )
        modelContext.insert(transaction)
        try modelContext.save()
    }

    func transfer(amount: Int, from source: Pot, to target: Pot, note: String? = nil) throws {
        try validatePositive(amount)
        guard source.persistentModelID != target.persistentModelID else {
            throw SeedError.sameSourceAndTarget
        }
        guard source.balance >= amount else {
            throw SeedError.insufficientBalance
        }
        source.balance -= amount
        target.balance += amount
        let now = Date.now
        source.updatedAt = now
        target.updatedAt = now
        let transaction = Transaction(
            amount: amount,
            type: .transfer,
            sourcePot: source,
            targetPot: target,
            note: trimmedNote(note),
            date: now
        )
        modelContext.insert(transaction)
        try modelContext.save()
    }

    private func validatePositive(_ amount: Int) throws {
        guard amount > 0 else { throw SeedError.nonPositiveAmount }
    }

    private func trimmedNote(_ note: String?) -> String? {
        guard let note else { return nil }
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
