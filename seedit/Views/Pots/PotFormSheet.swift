import SwiftUI
import SwiftData

struct PotFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Tag.createdAt) private var allTags: [Tag]

    @State private var viewModel: PotFormViewModel
    @State private var showingDeleteConfirmation = false

    init(mode: PotFormViewModel.Mode, modelContext: ModelContext) {
        _viewModel = State(initialValue: PotFormViewModel(mode: mode, modelContext: modelContext))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Topfname", text: $viewModel.name)
                        .textInputAutocapitalization(.words)
                }

                tagsSection

                Section("Ziel") {
                    Toggle("Sparziel festlegen", isOn: $viewModel.hasTarget.animation())
                    if viewModel.hasTarget {
                        TextField("Zielbetrag in Seeds", text: $viewModel.targetAmountText)
                            .keyboardType(.numberPad)
                            .onChange(of: viewModel.targetAmountText) { _, newValue in
                                if Int(newValue) == 0 {
                                    withAnimation {
                                        viewModel.hasTarget = false
                                        viewModel.targetAmountText = ""
                                    }
                                }
                            }
                    } else {
                        Text("Ohne Ziel wächst der Topf unbegrenzt weiter.")
                            .font(.footnote)
                            .foregroundStyle(Color.seedTextMuted)
                    }
                }

                Section("Sparrate") {
                    Toggle("Sparrate festlegen", isOn: $viewModel.hasSavingsRate.animation())
                    if viewModel.hasSavingsRate {
                        TextField("Seeds pro Intervall", text: $viewModel.savingsAmountText)
                            .keyboardType(.numberPad)
                            .onChange(of: viewModel.savingsAmountText) { _, newValue in
                                if Int(newValue) == 0 {
                                    withAnimation {
                                        viewModel.hasSavingsRate = false
                                        viewModel.savingsAmountText = ""
                                    }
                                }
                            }

                        if viewModel.showsFrequencyPicker {
                            Picker("Intervall", selection: $viewModel.frequency) {
                                ForEach(frequencyOptions) { freq in
                                    Text(freq.displayName).tag(freq)
                                }
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                }

                if viewModel.isEditing {
                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            Label("Topf löschen", systemImage: "trash")
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .animation(.default, value: viewModel.savingsAmountText)
            .navigationTitle(viewModel.isEditing ? "Topf bearbeiten" : "Neuer Topf")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") { performSave() }
                        .disabled(!viewModel.canSave)
                }
            }
            .alert(
                "Wirklich löschen?",
                isPresented: $showingDeleteConfirmation
            ) {
                Button("Abbrechen", role: .cancel) {}
                Button("Löschen", role: .destructive) { performDelete() }
            } message: {
                Text("Der Topf wird unwiderruflich entfernt. Transaktionen bleiben erhalten.")
            }
        }
    }

    private var tagsSection: some View {
        Section {
            if allTags.isEmpty {
                Text("Noch keine Tags. Lege im Tab Tags welche an, um deine Töpfe zu organisieren.")
                    .font(.footnote)
                    .foregroundStyle(Color.seedTextMuted)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(allTags, id: \.persistentModelID) { tag in
                            Button {
                                viewModel.toggleTag(tag)
                            } label: {
                                TagChipView(
                                    name: tag.name,
                                    color: Color(hex: tag.colorHex) ?? .seedPrimary,
                                    isSelected: viewModel.selectedTagIDs.contains(tag.persistentModelID)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        } header: {
            Text("Tags")
        }
    }

    private var frequencyOptions: [SavingFrequency] {
        SavingFrequency.allCases.filter { $0 != .none }
    }

    private func performSave() {
        do {
            try viewModel.save(allTags: allTags)
            dismiss()
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }

    private func performDelete() {
        do {
            try viewModel.delete()
            dismiss()
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}
