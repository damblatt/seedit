import SwiftUI

struct TagChipView: View {
    let name: String
    var color: Color = .seedPrimary
    var isSelected: Bool = false
    var compact: Bool = false

    var body: some View {
        Text(name)
            .font(compact ? .caption2 : .caption.weight(.medium))
            .lineLimit(1)
            .padding(.horizontal, compact ? 8 : 10)
            .padding(.vertical, compact ? 3 : 5)
            .background(
                Capsule()
                    .fill(color.opacity(isSelected ? 0.85 : 0.18))
            )
            .foregroundStyle(isSelected ? Color.white : color)
            .overlay(
                Capsule()
                    .stroke(color.opacity(isSelected ? 0 : 0.35), lineWidth: 0.5)
            )
    }
}

extension Color {
    init?(hex: String) {
        var trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("#") { trimmed.removeFirst() }
        guard trimmed.count == 6 else { return nil }
        var rgb: UInt64 = 0
        guard Scanner(string: trimmed).scanHexInt64(&rgb) else { return nil }
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self = Color(red: r, green: g, blue: b)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 8) {
        TagChipView(name: "Reisen")
        TagChipView(name: "Notfall", color: Color(hex: "#B36A6A") ?? .red)
        TagChipView(name: "Auswahl aktiv", isSelected: true)
        TagChipView(name: "kompakt", compact: true)
    }
    .padding()
    .background(Color.seedBackground)
}
