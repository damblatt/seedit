import SwiftUI

extension Color {
    static let seedPrimary = Color(red: 107/255, green: 143/255, blue: 113/255)
    static let seedSecondary = Color(red: 168/255, green: 195/255, blue: 160/255)
    static let seedSurface = Color(red: 246/255, green: 248/255, blue: 245/255)
    static let seedOnPrimary = Color.white
    static let seedTextMuted = Color(red: 110/255, green: 116/255, blue: 110/255)

    static let seedBackground = Color(
        light: Color(red: 250/255, green: 252/255, blue: 249/255),
        dark: Color(red: 18/255, green: 22/255, blue: 19/255)
    )

    static let seedCard = Color(
        light: Color.white,
        dark: Color(red: 28/255, green: 32/255, blue: 29/255)
    )
}

private extension Color {
    init(light: Color, dark: Color) {
        self.init(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
    }
}
