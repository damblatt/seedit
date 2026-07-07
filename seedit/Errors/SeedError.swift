import Foundation

enum SeedError: LocalizedError {
    case nonPositiveAmount
    case insufficientBalance
    case sameSourceAndTarget
    case walletNotFound
    case settingsNotFound
    case potNameEmpty

    var errorDescription: String? {
        switch self {
        case .nonPositiveAmount:
            return "Der Betrag muss größer als 0 sein."
        case .insufficientBalance:
            return "Nicht genügend Seeds im Quell-Topf."
        case .sameSourceAndTarget:
            return "Quelle und Ziel dürfen nicht identisch sein."
        case .walletNotFound:
            return "Wallet-Topf konnte nicht gefunden werden."
        case .settingsNotFound:
            return "Einstellungen konnten nicht geladen werden."
        case .potNameEmpty:
            return "Der Topf benötigt einen Namen."
        }
    }
}
