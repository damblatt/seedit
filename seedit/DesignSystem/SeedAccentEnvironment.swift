import SwiftUI

private struct SeedAccentColorKey: EnvironmentKey {
    static let defaultValue: Color = Color.seedPrimary
}

extension EnvironmentValues {
    var seedAccent: Color {
        get { self[SeedAccentColorKey.self] }
        set { self[SeedAccentColorKey.self] = newValue }
    }
}
