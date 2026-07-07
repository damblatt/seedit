import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.seedAccent) private var accent
    @Query private var settingsList: [AppSettings]
    @Query(sort: \Pot.createdAt) private var pots: [Pot]

    @State private var viewModel: SettingsViewModel?
    @State private var interestRateText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                if let settings = settingsList.first {
                    generalSection(settings: settings)
                    interestSection(settings: settings)
                    if settings.useTieredInterest {
                        tieredInterestSection(settings: settings)
                    }
                } else {
                    Text("Einstellungen werden geladen…")
                        .foregroundStyle(Color.seedTextMuted)
                }

                aboutSection

                if let error = viewModel?.errorMessage {
                    Section {
                        Text(error).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Einstellungen")
            .onAppear {
                if viewModel == nil {
                    viewModel = SettingsViewModel(modelContext: modelContext)
                    _ = viewModel?.ensureSettings()
                }
                if let settings = settingsList.first {
                    interestRateText = String(format: "%g", settings.interestRate * 100)
                }
            }
        }
    }

    // MARK: - General

    private func generalSection(settings: AppSettings) -> some View {
        Section("Allgemein") {
            Picker("Erscheinungsbild", selection: Binding(
                get: { settings.theme },
                set: { viewModel?.update(\.theme, to: $0, on: settings) }
            )) {
                ForEach(AppTheme.allCases) { theme in
                    Text(theme.displayName).tag(theme)
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Akzentfarbe")
                    .font(.subheadline)
                HStack(spacing: 16) {
                    ForEach(AccentColorOption.allCases) { option in
                        accentSwatch(option, isSelected: settings.accentColor == option) {
                            viewModel?.update(\.accentColor, to: option, on: settings)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func accentSwatch(_ option: AccentColorOption, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(option.color)
                        .frame(width: 36, height: 36)
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
                .overlay(
                    Circle().stroke(isSelected ? Color.primary.opacity(0.4) : .clear, lineWidth: 2)
                )
                Text(option.displayName)
                    .font(.caption2)
                    .foregroundStyle(.primary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Interest

    private func interestSection(settings: AppSettings) -> some View {
        Section {
            Picker("Modus", selection: Binding(
                get: { settings.interestMode },
                set: { viewModel?.update(\.interestMode, to: $0, on: settings) }
            )) {
                ForEach(InterestMode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            Text(settings.interestMode.explanation)
                .font(.footnote)
                .foregroundStyle(Color.seedTextMuted)

            if settings.interestMode == .targetPot {
                Picker("Zieltopf", selection: Binding(
                    get: { settings.interestTargetPot },
                    set: { viewModel?.update(\.interestTargetPot, to: $0, on: settings) }
                )) {
                    ForEach(pots, id: \.persistentModelID) { pot in
                        Text(pot.name).tag(Pot?.some(pot))
                    }
                }
            }

            if !settings.useTieredInterest {
                HStack {
                    Text("Zinssatz pro Jahr")
                    Spacer()
                    TextField("0", text: $interestRateText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 70)
                        .onChange(of: interestRateText) { _, newValue in
                            let normalized = newValue.replacingOccurrences(of: ",", with: ".")
                            if let value = Double(normalized) {
                                viewModel?.update(\.interestRate, to: value / 100, on: settings)
                            }
                        }
                    Text("%").foregroundStyle(Color.seedTextMuted)
                }
            }

            Toggle("Gestaffelte Zinsen", isOn: Binding(
                get: { settings.useTieredInterest },
                set: { viewModel?.update(\.useTieredInterest, to: $0, on: settings) }
            ))

            payoutDateRow(settings: settings)
        } header: {
            Text("Zinsen")
        } footer: {
            if settings.useTieredInterest && settings.interestTiers.isEmpty {
                Text("Keine Stufen definiert — es werden keine Zinsen vergeben.")
            } else if !settings.useTieredInterest && settings.interestRate == 0 {
                Text("Zinssatz 0 % bedeutet, dass keine Zinsen vergeben werden.")
            }
        }
    }

    private func payoutDateRow(settings: AppSettings) -> some View {
        Group {
            Toggle("Auszahlungsdatum festlegen", isOn: Binding(
                get: { settings.payoutDate != nil },
                set: { newValue in
                    viewModel?.update(\.payoutDate, to: newValue ? Self.defaultPayoutDate() : nil, on: settings)
                }
            ))
            if settings.payoutDate != nil {
                DatePicker(
                    "Datum",
                    selection: Binding(
                        get: { settings.payoutDate ?? Self.defaultPayoutDate() },
                        set: { viewModel?.update(\.payoutDate, to: $0, on: settings) }
                    ),
                    displayedComponents: .date
                )
            }
        }
    }

    private static func defaultPayoutDate() -> Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = calendar.component(.year, from: .now)
        components.month = 12
        components.day = 31
        return calendar.date(from: components) ?? .now
    }

    // MARK: - Tiered Interest

    private func tieredInterestSection(settings: AppSettings) -> some View {
        Section {
            ForEach(settings.sortedInterestTiers, id: \.persistentModelID) { tier in
                TierRowView(
                    tier: tier,
                    onChangeLower: { viewModel?.updateTier(tier, lowerBound: $0) },
                    onChangeUpper: { viewModel?.updateTier(tier, upperBound: .some($0)) },
                    onChangeRate: { viewModel?.updateTier(tier, rate: $0) },
                    onDelete: { viewModel?.removeTier(tier, from: settings) }
                )
            }

            Button {
                viewModel?.addTier(to: settings)
            } label: {
                Label("Weitere Stufe hinzufügen", systemImage: "plus.circle.fill")
                    .foregroundStyle(accent)
            }

            let issues = viewModel?.validationIssues(for: settings) ?? []
            if !issues.isEmpty {
                ForEach(issues, id: \.self) { issue in
                    Label(issue, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        } header: {
            Text("Staffelung")
        } footer: {
            Text("Zinsen werden je nach Betrag in der entsprechenden Stufe berechnet. Lasse die Obergrenze leer, um die letzte Stufe offen zu halten. Die Konfiguration bleibt beim Deaktivieren erhalten.")
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                SeedIcon(size: 28)
                VStack(alignment: .leading) {
                    Text("Seedit")
                        .font(.headline)
                    Text("Dein virtueller Vermögenstracker.")
                        .font(.caption)
                        .foregroundStyle(Color.seedTextMuted)
                }
            }
        }
    }
}

private struct TierRowView: View {
    let tier: InterestTier
    let onChangeLower: (Int) -> Void
    let onChangeUpper: (Int?) -> Void
    let onChangeRate: (Double) -> Void
    let onDelete: () -> Void

    @State private var lowerText: String = ""
    @State private var upperText: String = ""
    @State private var rateText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Von", text: $lowerText)
                    .keyboardType(.numberPad)
                    .onChange(of: lowerText) { _, newValue in
                        if let value = Int(newValue) { onChangeLower(value) }
                    }
                Text("–").foregroundStyle(Color.seedTextMuted)
                TextField("Bis (leer = ∞)", text: $upperText)
                    .keyboardType(.numberPad)
                    .onChange(of: upperText) { _, newValue in
                        onChangeUpper(newValue.isEmpty ? nil : Int(newValue))
                    }
                SeedIcon(size: 14)
            }

            HStack {
                Text("Zinssatz")
                    .font(.caption)
                    .foregroundStyle(Color.seedTextMuted)
                TextField("%", text: $rateText)
                    .keyboardType(.decimalPad)
                    .onChange(of: rateText) { _, newValue in
                        let normalized = newValue.replacingOccurrences(of: ",", with: ".")
                        if let value = Double(normalized) {
                            onChangeRate(value / 100)
                        }
                    }
                Text("%")
                    .font(.caption)
                    .foregroundStyle(Color.seedTextMuted)

                Spacer()

                Button(role: .destructive) { onDelete() } label: {
                    Image(systemName: "minus.circle.fill")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
        .onAppear {
            lowerText = String(tier.lowerBound)
            upperText = tier.upperBound.map(String.init) ?? ""
            rateText = String(format: "%g", tier.rate * 100)
        }
    }
}
