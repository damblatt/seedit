import Foundation

enum SavingFrequency: String, Codable, CaseIterable, Identifiable {
    case none
    case weekly
    case monthly
    case yearly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none: return "Keine"
        case .weekly: return "/ Monat"
        case .monthly: return "/ Monat"
        case .yearly: return "/ Jahr"
        }
    }

    var perMonthMultiplier: Double {
        switch self {
        case .none: return 0
        case .weekly: return 52.0 / 12.0
        case .monthly: return 1
        case .yearly: return 1.0 / 12.0
        }
    }
}
