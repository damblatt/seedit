import SwiftUI
import SwiftData

struct TagFormSheet: View {
    enum Mode: Equatable {
        case create
        case edit(Tag)
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let mode: Mode

    @State private var name: String = ""
    @State private var colorHex: String = "#6B8F71"
    @State private var errorMessage: String?

    private let palette: [String] = [
        "#6B8F71", "#4A6E52", "#869E7A", "#8A915C",
        "#7A8B99", "#B36A6A", "#C28A4A", "#5A7AA8"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("z. B. Reisen", text: $name)
                        .textInputAutocapitalization(.words)
                }

                Section("Farbe") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(palette, id: \.self) { hex in
                            colorSwatch(hex: hex)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Vorschau") {
                    TagChipView(name: name.isEmpty ? "Tag" : name, color: Color(hex: colorHex) ?? .seedPrimary)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(isEditing ? "Tag bearbeiten" : "Neuer Tag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") { performSave() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: loadInitialValues)
        }
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private func loadInitialValues() {
        if case .edit(let tag) = mode {
            name = tag.name
            colorHex = tag.colorHex
        }
    }

    private func colorSwatch(hex: String) -> some View {
        Button {
            colorHex = hex
        } label: {
            ZStack {
                Circle()
                    .fill(Color(hex: hex) ?? .seedPrimary)
                    .frame(height: 40)
                if colorHex == hex {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .font(.subheadline.weight(.bold))
                }
            }
            .overlay(
                Circle().stroke(colorHex == hex ? Color.primary.opacity(0.3) : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    private func performSave() {
        let viewModel = TagsViewModel(modelContext: modelContext)
        do {
            switch mode {
            case .create:
                try viewModel.createTag(name: name, colorHex: colorHex)
            case .edit(let tag):
                try viewModel.updateTag(tag, name: name, colorHex: colorHex)
            }
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
