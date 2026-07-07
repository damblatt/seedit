import Foundation
import SwiftData

@Model
final class Tag {
    var name: String = ""
    var colorHex: String = "#6B8F71"
    var createdAt: Date = Date.distantPast

    @Relationship(deleteRule: .nullify, inverse: \Pot.tags)
    var pots: [Pot] = []

    init(name: String, colorHex: String = "#6B8F71", createdAt: Date = .now) {
        self.name = name
        self.colorHex = colorHex
        self.createdAt = createdAt
    }
}
