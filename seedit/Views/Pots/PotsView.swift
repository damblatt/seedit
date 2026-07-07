import SwiftUI
import SwiftData

struct PotsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.seedAccent) private var accent
    @Query(sort: \Pot.createdAt) private var pots: [Pot]
    @Query(sort: \Tag.createdAt) private var allTags: [Tag]

    @State private var viewModel: PotsViewModel?
    @State private var showingCreatePot = false
    @State private var selectedTagIDs: Set<PersistentIdentifier> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if !allTags.isEmpty {
                        tagFilterBar
                    }

                    if let wallet = viewModel?.walletPot(pots: pots), selectedTagIDs.isEmpty {
                        NavigationLink(value: wallet.persistentModelID) {
                            WalletCardView(wallet: wallet)
                        }
                        .buttonStyle(.plain)
                    }

                    sectionHeader

                    let userPots = filteredPots
                    if userPots.isEmpty {
                        emptyState
                    } else {
                        ForEach(userPots, id: \.persistentModelID) { pot in
                            NavigationLink(value: pot.persistentModelID) {
                                PotCardView(
                                    pot: pot,
                                    onTagTap: { toggleTag($0) },
                                    selectedTagIDs: selectedTagIDs
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.seedBackground)
            .navigationTitle("Töpfe")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreatePot = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .navigationDestination(for: PersistentIdentifier.self) { id in
                if let pot = pots.first(where: { $0.persistentModelID == id }) {
                    PotDetailView(pot: pot)
                }
            }
            .sheet(isPresented: $showingCreatePot) {
                PotFormSheet(mode: .create, modelContext: modelContext)
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = PotsViewModel(modelContext: modelContext)
                }
            }
        }
    }

    private var tagFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    selectedTagIDs.removeAll()
                } label: {
                    TagChipView(
                        name: "Alle",
                        color: accent,
                        isSelected: selectedTagIDs.isEmpty
                    )
                }
                .buttonStyle(.plain)

                ForEach(allTags, id: \.persistentModelID) { tag in
                    Button {
                        toggleTag(tag)
                    } label: {
                        TagChipView(
                            name: tag.name,
                            color: Color(hex: tag.colorHex) ?? accent,
                            isSelected: selectedTagIDs.contains(tag.persistentModelID)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var filteredPots: [Pot] {
        let userPots = viewModel?.userPots(pots: pots) ?? []
        guard !selectedTagIDs.isEmpty else { return userPots }
        return userPots.filter { pot in
            !selectedTagIDs.intersection(pot.tags.map(\.persistentModelID)).isEmpty
        }
    }

    private func toggleTag(_ tag: Tag) {
        let id = tag.persistentModelID
        if selectedTagIDs.contains(id) {
            selectedTagIDs.remove(id)
        } else {
            selectedTagIDs.insert(id)
        }
    }

    private var sectionHeader: some View {
        HStack {
            Text(selectedTagIDs.isEmpty ? "Meine Töpfe" : "Gefiltert")
                .font(.headline)
            Spacer()
            if !selectedTagIDs.isEmpty {
                Button("Filter zurücksetzen") {
                    selectedTagIDs.removeAll()
                }
                .font(.caption)
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            FlowerpotIcon(size: 56, filled: false)
                .foregroundStyle(accent.opacity(0.7))
            Text(selectedTagIDs.isEmpty ? "Noch keine Töpfe" : "Keine Töpfe in dieser Auswahl")
                .font(.headline)
            Text(selectedTagIDs.isEmpty
                 ? "Lege deinen ersten Spartopf an, um Seeds zuzuweisen."
                 : "Passe deine Tag-Auswahl an oder erstelle einen neuen Topf.")
                .font(.subheadline)
                .foregroundStyle(Color.seedTextMuted)
                .multilineTextAlignment(.center)
            Button {
                showingCreatePot = true
            } label: {
                Label("Neuer Topf", systemImage: "plus")
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.seedCard)
        )
    }
}
