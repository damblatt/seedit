import Foundation
import SwiftData

@Model
final class Transaction {
    var amount: Int
    var date: Date
    var type: TransactionType
    var sourcePot: Pot?
    var targetPot: Pot?
    var note: String?

    init(
        amount: Int,
        type: TransactionType,
        sourcePot: Pot? = nil,
        targetPot: Pot? = nil,
        note: String? = nil,
        date: Date = .now
    ) {
        self.amount = amount
        self.type = type
        self.sourcePot = sourcePot
        self.targetPot = targetPot
        self.note = note
        self.date = date
    }
}
