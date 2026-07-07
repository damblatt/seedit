import Foundation
import SwiftData

@Observable
@MainActor
final class PotDetailViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func transactions(for pot: Pot) -> [Transaction] {
        let combined = pot.outgoingTransactions + pot.incomingTransactions
        return combined.sorted { $0.date > $1.date }
    }

    func counterpartName(for transaction: Transaction, relativeTo pot: Pot) -> String? {
        switch transaction.type {
        case .deposit:
            return nil
        case .withdraw:
            return nil
        case .transfer:
            if transaction.sourcePot?.persistentModelID == pot.persistentModelID {
                return transaction.targetPot?.name
            } else {
                return transaction.sourcePot?.name
            }
        }
    }

    func signedAmount(for transaction: Transaction, relativeTo pot: Pot) -> Int {
        switch transaction.type {
        case .deposit:
            return transaction.amount
        case .withdraw:
            return -transaction.amount
        case .transfer:
            if transaction.sourcePot?.persistentModelID == pot.persistentModelID {
                return -transaction.amount
            } else {
                return transaction.amount
            }
        }
    }
}
