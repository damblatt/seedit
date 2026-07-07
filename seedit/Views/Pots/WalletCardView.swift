import SwiftUI

struct WalletCardView: View {
    let wallet: Pot

    @Environment(\.seedAccent) private var accent

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(accent.opacity(0.15))
                Image(systemName: "wallet.bifold.fill")
                    .font(.title2)
                    .foregroundStyle(accent)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 4) {
                Text("Wallet")
                    .font(.headline)
                Text("Nicht zugewiesene Seeds")
                    .font(.caption)
                    .foregroundStyle(Color.seedTextMuted)
            }
            Spacer()
            SeedAmountView(amount: wallet.balance, font: .body.weight(.semibold), iconSize: 16)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.seedCard)
                .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
        )
    }
}
