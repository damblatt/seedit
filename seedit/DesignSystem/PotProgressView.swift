import SwiftUI

struct PotProgressView: View {
    let pot: Pot
    var size: CGFloat = 64

    @Environment(\.seedAccent) private var accent

    var body: some View {
        if pot.isWallet {
            walletGlyph
        } else if let target = pot.targetAmount, target > 0 {
            let progress = pot.progress ?? 0
            TreeGrowthView(progress: progress, size: size)
        } else {
            TreeGrowthView(progress: evergrowingProgress(balance: pot.balance), size: size)
        }
    }

    private var walletGlyph: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(accent.opacity(0.15))
            Image(systemName: "wallet.bifold.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(accent)
                .padding(size * 0.22)
        }
        .frame(width: size, height: size)
    }

    private func evergrowingProgress(balance: Int) -> Double {
        let maxBalance: Double = 5000 // Ab hier erhöht sich der Wert nicht mehr
        guard balance > 0 else { return 0 }
        let scaled = log10(Double(balance) + 1) / log10(maxBalance + 1)
        return min(max(scaled, 0), 1)
    }
}
