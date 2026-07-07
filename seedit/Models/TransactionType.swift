import Foundation

enum TransactionType: String, Codable, CaseIterable, Identifiable {
    case deposit
    case withdraw
    case transfer

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .deposit: return "Einzahlung"
        case .withdraw: return "Auszahlung"
        case .transfer: return "Transfer"
        }
    }

    var systemImage: String {
        switch self {
        case .deposit: return "arrow.down.circle"
        case .withdraw: return "arrow.up.circle"
        case .transfer: return "arrow.left.arrow.right.circle"
        }
    }
}
