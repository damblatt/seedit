import SwiftUI
import SwiftData

struct PotCardView: View {
    let pot: Pot
    var onTagTap: ((Tag) -> Void)? = nil
    var selectedTagIDs: Set<PersistentIdentifier> = []

    @Environment(\.seedAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                PotProgressView(pot: pot, size: 64)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        Text(pot.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.seedTextMuted)
                    }

                    if let target = pot.targetAmount {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            balanceItem
                            Spacer(minLength: 8)
                            goalItem(target: target)
                        }
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            balanceItem
                            Spacer(minLength: 8)
                            HStack(spacing: 6) {
                                Image(systemName: "infinity")
                                    .font(.caption2)
                                Text("Evergrowing")
                                    .font(.caption.weight(.medium))
                            }
                            .foregroundStyle(accent)
                        }
                    }

                    if pot.savingFrequency != .none, let amount = pot.savingsAmount {
                        HStack(spacing: 4) {
                            Text("+")
                            SeedAmountView(amount: amount, font: .caption2, iconSize: 10)
                            Text(pot.savingFrequency.displayName)
                        }
                        .font(.caption2)
                        .foregroundStyle(Color.seedTextMuted)
                    }
                }
            }

            if pot.targetAmount != nil, let progress = pot.progress {
                HStack(spacing: 8) {
                    ProgressView(value: progress)
                        .tint(accent)
                    Text("\(Int((progress * 100).rounded())) %")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(accent)
                        .frame(minWidth: 36, alignment: .trailing)
                }
            }

            if !pot.tags.isEmpty {
                tagsRow
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.seedCard)
                .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
        )
    }

    private var balanceItem: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            SeedAmountView(amount: pot.balance, font: .title3.weight(.bold), iconSize: 16)
                .foregroundStyle(.primary)
        }
    }

    private func goalItem(target: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("Ziel")
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.seedTextMuted)
            SeedAmountView(amount: target, font: .subheadline.weight(.semibold), iconSize: 13)
                .foregroundStyle(Color.seedTextMuted)
        }
    }

    private var tagsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                Text("Tags")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.seedTextMuted)
                ForEach(pot.tags, id: \.persistentModelID) { tag in
                    Button {
                        onTagTap?(tag)
                    } label: {
                        TagChipView(
                            name: tag.name,
                            color: Color(hex: tag.colorHex) ?? accent,
                            isSelected: selectedTagIDs.contains(tag.persistentModelID),
                            compact: true
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(onTagTap == nil)
                }
            }
        }
    }
}
