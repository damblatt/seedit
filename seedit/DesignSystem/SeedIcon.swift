import SwiftUI

struct SeedIcon: View {
    var size: CGFloat = 32

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.seedPrimary)
            Image(systemName: "leaf.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.seedOnPrimary)
                .padding(size * 0.22)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Seeds")
    }
}

#Preview {
    HStack(spacing: 16) {
        SeedIcon(size: 24)
        SeedIcon(size: 48)
        SeedIcon(size: 96)
    }
    .padding()
    .background(Color.seedBackground)
}
