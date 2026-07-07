import SwiftUI

struct PotStateRowView: View {
    let pot: Pot

    @Environment(\.seedAccent) private var accent

    var body: some View {
        HStack(spacing: 12) {
            FlowerpotIcon(size: 22)
                .foregroundStyle(accent)
                .frame(width: 32, height: 32)
                .background(Circle().fill(accent.opacity(0.15)))

            VStack(alignment: .leading, spacing: 2) {
                Text(pot.name)
                    .font(.subheadline.weight(.medium))
                if let target = pot.targetAmount {
                    HStack(spacing: 4) {
                        Text("Ziel:")
                            .font(.caption2)
                            .foregroundStyle(Color.seedTextMuted)
                        SeedAmountView(amount: target, font: .caption2, iconSize: 10)
                            .foregroundStyle(Color.seedTextMuted)
                    }
                } else if !pot.tags.isEmpty {
                    Text(pot.tags.map(\.name).joined(separator: " · "))
                        .font(.caption2)
                        .foregroundStyle(Color.seedTextMuted)
                        .lineLimit(1)
                }
            }

            Spacer()

            SeedAmountView(amount: pot.balance, font: .subheadline.weight(.semibold).monospacedDigit(), iconSize: 14)
        }
    }
}
