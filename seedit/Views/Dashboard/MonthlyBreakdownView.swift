import SwiftUI

struct MonthlyBreakdownView: View {
    let contributions: [DashboardViewModel.MonthlyContribution]
    let totalMonthly: Double

    @Environment(\.seedAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .foregroundStyle(accent)
                Text("Monatlicher Sparplan")
                    .font(.headline)
                Spacer()
            }

            if contributions.isEmpty {
                Text("Lege Sparraten in deinen Töpfen fest, um eine Monatsrechnung zu sehen.")
                    .font(.subheadline)
                    .foregroundStyle(Color.seedTextMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
            } else {
                VStack(spacing: 8) {
                    ForEach(contributions) { contribution in
                        row(for: contribution)
                    }
                    Divider().padding(.vertical, 4)
                    totalRow
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.seedCard)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 2)
        )
    }

    private func row(for contribution: DashboardViewModel.MonthlyContribution) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(contribution.potName)
                    .font(.subheadline.weight(.medium))
                HStack(spacing: 4) {
                    SeedAmountView(amount: contribution.amount, font: .caption2, iconSize: 10)
                    Text("· \(contribution.frequencyDisplay)")
                        .font(.caption2)
                        .foregroundStyle(Color.seedTextMuted)
                }
            }
            Spacer()
            monthlyText(contribution.monthlyEquivalent, font: .subheadline.monospacedDigit())
        }
    }

    private var totalRow: some View {
        HStack {
            Text("Total monatlich")
                .font(.subheadline.weight(.semibold))
            Spacer()
            monthlyText(totalMonthly, font: .headline.monospacedDigit(), color: accent)
        }
    }

    private func monthlyText(_ value: Double, font: Font, color: Color = .primary) -> some View {
        let rounded = Int(value.rounded())
        return HStack(spacing: 4) {
            SeedAmountView(amount: rounded, font: font, iconSize: 14)
                .foregroundStyle(color)
            Text("/ Monat")
                .font(.caption)
                .foregroundStyle(Color.seedTextMuted)
        }
    }
}
