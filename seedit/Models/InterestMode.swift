import Foundation

enum InterestMode: String, Codable, CaseIterable, Identifiable {
    case targetPot
    case fairShare

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .targetPot: return "Zieltopf"
        case .fairShare: return "Fair Share"
        }
    }

    var explanation: String {
        switch self {
        case .targetPot: return "Alle Zinsen fließen in einen gewählten Topf."
        case .fairShare: return "Zinsen werden proportional auf alle Töpfe verteilt."
        }
    }
}
