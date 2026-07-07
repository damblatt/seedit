import SwiftUI
import SwiftData

struct TagsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.seedAccent) private var accent
    @Query(sort: \Tag.createdAt) private var tags: [Tag]

    @State private var viewModel: TagsViewModel?
    @State private var showingCreate = false
    @State private var editingTag: Tag?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if tags.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(tags, id: \.persistentModelID) { tag in
                            row(for: tag)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color.seedBackground)
            .navigationTitle("Tags")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreate = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingCreate) {
                TagFormSheet(mode: .create)
            }
            .sheet(item: $editingTag) { tag in
                TagFormSheet(mode: .edit(tag))
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = TagsViewModel(modelContext: modelContext)
                }
            }
            .alert("Fehler", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func row(for tag: Tag) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: tag.colorHex) ?? .seedPrimary)
                .frame(width: 18, height: 18)
            Text(tag.name)
                .font(.body)
            Spacer()
            Text("\(tag.pots.count)")
                .font(.caption)
                .foregroundStyle(Color.seedTextMuted)
        }
        .contentShape(Rectangle())
        .onTapGesture { editingTag = tag }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                deleteTag(tag)
            } label: {
                Label("Löschen", systemImage: "trash")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tag")
                .font(.system(size: 56))
                .foregroundStyle(accent.opacity(0.7))
            Text("Noch keine Tags")
                .font(.headline)
            Text("Tags helfen dir, deine Töpfe zu organisieren.")
                .font(.subheadline)
                .foregroundStyle(Color.seedTextMuted)
                .multilineTextAlignment(.center)
            Button {
                showingCreate = true
            } label: {
                Label("Neuer Tag", systemImage: "plus")
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func deleteTag(_ tag: Tag) {
        do {
            try viewModel?.deleteTag(tag)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
