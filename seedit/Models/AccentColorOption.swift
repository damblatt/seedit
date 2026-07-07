import SwiftUI

enum AccentColorOption: String, Codable, CaseIterable, Identifiable {
    case sage
    case forest
    case moss
    case olive

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sage: return "Salbei"
        case .forest: return "Wald"
        case .moss: return "Moos"
        case .olive: return "Olive"
        }
    }

    var color: Color {
        switch self {
        case .sage:   return Color(red: 107/255, green: 143/255, blue: 113/255)
        case .forest: return Color(red:  74/255, green: 110/255, blue:  82/255)
        case .moss:   return Color(red: 134/255, green: 158/255, blue: 122/255)
        case .olive:  return Color(red: 138/255, green: 145/255, blue:  92/255)
        }
    }
}
