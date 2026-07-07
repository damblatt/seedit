import SwiftUI

struct TransactionHistoryRow: View {
    let transaction: Transaction
    let signedAmount: Int
    let counterpartName: String?

    @Environment(\.seedAccent) private var accent

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.type.systemImage)
                .font(.title3)
                .foregroundStyle(accent)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                if let note = transaction.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(Color.seedTextMuted)
                        .lineLimit(2)
                }
                Text(transaction.date, format: .dateTime.day().month().year().hour().minute())
                    .font(.caption2)
                    .foregroundStyle(Color.seedTextMuted)
            }

            Spacer()

            SeedAmountView(amount: signedAmount, font: .body.weight(.semibold), iconSize: 14, signed: true)
                .foregroundStyle(signedAmount >= 0 ? accent : Color.seedTextMuted)
        }
        .padding(.vertical, 4)
    }

    private var title: String {
        switch transaction.type {
        case .deposit:
            return "Einzahlung"
        case .withdraw:
            return "Auszahlung"
        case .transfer:
            if let counterpartName {
                return signedAmount >= 0
                    ? "Transfer von \(counterpartName)"
                    : "Transfer nach \(counterpartName)"
            }
            return "Transfer"
        }
    }
}
