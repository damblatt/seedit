import SwiftUI

struct TreeGrowthView: View {
    let progress: Double
    var size: CGFloat = 64

    var body: some View {
        let stage = growthStage(for: progress)
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.seedSurface)
            VStack(spacing: 0) {
                stageView(stage)
                    .frame(height: size * 0.7)
                soil
                    .frame(height: size * 0.18)
            }
            .padding(.horizontal, size * 0.1)
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.55, dampingFraction: 0.8), value: stage)
    }

    @ViewBuilder
    private func stageView(_ stage: GrowthStage) -> some View {
        switch stage {
        case .seed:
            Image(systemName: "circle.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.seedPrimary.opacity(0.6))
                .padding(size * 0.25)
        case .sprout:
            Image(systemName: "apple.meditate")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.seedPrimary)
                .padding(size * 0.1)
        case .sapling:
            Image(systemName: "camera.macro")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.seedPrimary)
                .padding(size * 0.1)
        case .tree:
            Image(systemName: "tree.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.seedPrimary)
                .padding(size * 0.05)
        }
    }

    private var soil: some View {
        Capsule()
            .fill(Color.seedTextMuted.opacity(0.35))
    }

    private func growthStage(for progress: Double) -> GrowthStage {
        switch progress {
        case ..<0.01: return .seed
        case ..<0.20: return .sprout
        case ..<1.0: return .sapling
        default: return .tree
        }
    }

    private enum GrowthStage: Comparable {
        case seed, sprout, sapling, tree
    }
}

#Preview {
    HStack(spacing: 12) {
        TreeGrowthView(progress: 0.0)
        TreeGrowthView(progress: 0.2)
        TreeGrowthView(progress: 0.5)
        TreeGrowthView(progress: 0.9)
    }
    .padding()
    .background(Color.seedBackground)
}
