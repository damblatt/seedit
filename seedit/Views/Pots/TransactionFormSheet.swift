import SwiftUI
import SwiftData

struct TransactionFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let allPots: [Pot]
    @State private var viewModel: TransactionFormViewModel

    init(
        modelContext: ModelContext,
        allPots: [Pot],
        initialType: TransactionType,
        sourcePot: Pot? = nil,
        targetPot: Pot? = nil
    ) {
        self.allPots = allPots
        _viewModel = State(initialValue: TransactionFormViewModel(
            modelContext: modelContext,
            initialType: initialType,
            sourcePot: sourcePot,
            targetPot: targetPot
        ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Typ") {
                    Picker("Transaktionstyp", selection: $viewModel.type) {
                        ForEach(TransactionType.allCases) { type in
                            Label(type.displayName, systemImage: type.systemImage).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Betrag") {
                    TextField("Seeds", text: $viewModel.amountText)
                        .keyboardType(.numberPad)
                }

                Section("Töpfe") {
                    if viewModel.type == .withdraw || viewModel.type == .transfer {
                        Picker("Von", selection: $viewModel.sourcePot) {
                            Text("Auswählen").tag(Pot?.none)
                            ForEach(allPots, id: \.persistentModelID) { pot in
                                Text(pot.name).tag(Pot?.some(pot))
                            }
                        }
                    }
                    if viewModel.type == .deposit || viewModel.type == .transfer {
                        Picker("Nach", selection: $viewModel.targetPot) {
                            Text("Auswählen").tag(Pot?.none)
                            ForEach(allPots, id: \.persistentModelID) { pot in
                                Text(pot.name).tag(Pot?.some(pot))
                            }
                        }
                    }
                }

                Section("Notiz (optional)") {
                    TextField("z. B. Geschenkgeld", text: $viewModel.note, axis: .vertical)
                        .lineLimit(1...4)
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Transaktion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ausführen") { performSubmit() }
                        .disabled(!viewModel.canSubmit)
                }
            }
        }
    }

    private func performSubmit() {
        do {
            try viewModel.submit()
            dismiss()
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}
