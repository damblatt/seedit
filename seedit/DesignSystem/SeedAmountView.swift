import SwiftUI

struct SeedAmountView: View {
    let amount: Int
    var font: Font = .body
    var iconSize: CGFloat = 16
    var signed: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(font.monospacedDigit())
                .contentTransition(.numericText(value: Double(amount)))
            SeedIcon(size: iconSize)
        }
    }

    private var text: String {
        signed ? SeedsFormatter.signedNumber(amount) : SeedsFormatter.number(amount)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        SeedAmountView(amount: 100, font: .body)
        SeedAmountView(amount: 12_345, font: .title, iconSize: 24)
        SeedAmountView(amount: -50, font: .subheadline, signed: true)
    }
    .padding()
    .background(Color.seedBackground)
}
