import SwiftUI

struct TotalBudgetHeaderView: View {
    let totalBudget: Int
    let walletBalance: Int
    let boundBalance: Int

    @Environment(\.seedAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                SeedIcon(size: 56)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Gesamtvermögen")
                        .font(.subheadline)
                        .foregroundStyle(Color.seedTextMuted)
                    SeedAmountView(amount: totalBudget, font: .title.weight(.bold), iconSize: 22)
                }
                Spacer()
            }

            HStack(spacing: 16) {
                breakdownChip(title: "Frei verfügbar", amount: walletBalance, icon: "wallet.bifold.fill")
                breakdownChip(title: "In Töpfen", amount: boundBalance, icon: "lock.fill")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.seedCard)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 2)
        )
    }

    private func breakdownChip(title: String, amount: Int, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(accent)
                .frame(width: 28, height: 28)
                .background(Circle().fill(accent.opacity(0.15)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.seedTextMuted)
                SeedAmountView(amount: amount, font: .subheadline.weight(.semibold), iconSize: 14)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.seedSurface)
        )
    }
}
