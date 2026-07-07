import SwiftUI
import SwiftData

struct PotDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.seedAccent) private var accent
    @Query private var allPots: [Pot]

    let pot: Pot

    @State private var viewModel: PotDetailViewModel?
    @State private var transactionSheet: TransactionType?
    @State private var showingEditSheet = false
    @State private var headerStartDate: Date = .now

    private let countDuration: Double = 1.8
    private let swayPeriod: Double = 4.8

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if !pot.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(pot.tags, id: \.persistentModelID) { tag in
                                TagChipView(
                                    name: tag.name,
                                    color: Color(hex: tag.colorHex) ?? accent
                                )
                            }
                        }
                    }
                }
                header
                if pot.targetAmount != nil {
                    progressDetails
                }
                actions
                history
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 20)
        }
        .background(Color.seedBackground)
        .navigationTitle(pot.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if !pot.isWallet {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Bearbeiten") { showingEditSheet = true }
                }
            }
        }
        .sheet(item: $transactionSheet) { type in
            TransactionFormSheet(
                modelContext: modelContext,
                allPots: allPots,
                initialType: type,
                sourcePot: type == .deposit ? nil : pot,
                targetPot: type == .withdraw ? nil : pot
            )
        }
        .sheet(isPresented: $showingEditSheet) {
            PotFormSheet(mode: .edit(pot), modelContext: modelContext)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = PotDetailViewModel(modelContext: modelContext)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 16) {
            if pot.isWallet {
                PotProgressView(pot: pot, size: 140)
                SeedAmountView(amount: pot.balance, font: .largeTitle.weight(.bold), iconSize: 28)
            } else {
                animatedHero
            }

            if pot.savingFrequency != .none, let amount = pot.savingsAmount {
                HStack(spacing: 4) {
                    Text("Sparplan:")
                    SeedAmountView(amount: amount, font: .footnote, iconSize: 11)
                    Text(pot.savingFrequency.displayName)
                }
                .font(.footnote)
                .foregroundStyle(Color.seedTextMuted)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.seedCard)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 2)
        )
    }

    private var animatedHero: some View {
        TimelineView(.animation) { context in
            let elapsed = max(context.date.timeIntervalSince(headerStartDate), 0)
            let countT = min(elapsed / countDuration, 1)
            let eased = 1 - pow(1 - countT, 4)
            let plantProgress = eased * finalPlantProgress
            let currentBalance = Int((eased * Double(pot.balance)).rounded())
            let swayPhase = elapsed / swayPeriod

            VStack(spacing: 12) {
                VineGrowthView(progress: plantProgress, swayPhase: swayPhase)
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(currentBalance)")
                        .font(.largeTitle.weight(.bold).monospacedDigit())
                    SeedIcon(size: 28)
                }

                Group {
                    if let target = pot.targetAmount {
                        HStack(spacing: 4) {
                            Text("/")
                            SeedAmountView(amount: target, font: .subheadline, iconSize: 14)
                        }
                        .foregroundStyle(Color.seedTextMuted)
                    } else {
                        Text("Evergrowing")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(accent)
                    }
                }
            }
        }
    }

    private var finalPlantProgress: Double {
        if let target = pot.targetAmount, target > 0 {
            return min(Double(pot.balance) / Double(target), 1.0)
        }
        guard pot.balance > 0 else { return 0 }
        let scaled = log10(Double(pot.balance) + 1) / 5.0
        return min(max(scaled, 0), 1)
    }

    @ViewBuilder
    private var progressDetails: some View {
        if let target = pot.targetAmount {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Sparziel")
                        .font(.headline)
                    Spacer()
                    HStack(spacing: 4) {
                        SeedAmountView(amount: pot.balance, font: .subheadline.monospacedDigit(), iconSize: 12)
                        Text("/")
                        SeedAmountView(amount: target, font: .subheadline.monospacedDigit(), iconSize: 12)
                    }
                    .foregroundStyle(Color.seedTextMuted)
                }

                if let progress = pot.progress {
                    ProgressView(value: progress)
                        .tint(accent)
                }

                HStack(alignment: .firstTextBaseline) {
                    if let remaining = pot.remainingToTarget, remaining > 0 {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.up.right.circle.fill")
                                .foregroundStyle(accent)
                            Text("Noch")
                            SeedAmountView(amount: remaining, font: .subheadline, iconSize: 13)
                            Text("bis zum Ziel")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    } else {
                        Spacer().frame(height: 0)
                    }
                    Spacer()
                    Text(percentageText)
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(accent)
                }

                if let months = pot.monthsToTarget, months.isFinite {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .foregroundStyle(Color.seedTextMuted)
                        Text(etaText(months: months))
                            .font(.subheadline)
                            .foregroundStyle(Color.seedTextMuted)
                    }
                } else if (pot.remainingToTarget ?? 0) > 0 {
                    Text("Lege eine Sparrate fest, um eine Prognose zu sehen.")
                        .font(.footnote)
                        .foregroundStyle(Color.seedTextMuted)
                } else {
                    Text("Ziel erreicht! 🌱")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accent)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.seedCard)
                    .shadow(color: Color.black.opacity(0.04), radius: 8, y: 2)
            )
        }
    }

    private var percentageText: String {
        let pct = Int(((pot.progress ?? 0) * 100).rounded())
        return "\(pct) %"
    }

    private func etaText(months: Double) -> String {
        let rounded = max(months.rounded(.up), 1)
        let monthsInt = Int(rounded)
        if monthsInt < 12 {
            return monthsInt == 1
                ? "Ziel in ca. 1 Monat erreicht"
                : "Ziel in ca. \(monthsInt) Monaten erreicht"
        }
        let years = monthsInt / 12
        let remainder = monthsInt % 12
        if remainder == 0 {
            return years == 1 ? "Ziel in ca. 1 Jahr erreicht" : "Ziel in ca. \(years) Jahren erreicht"
        }
        return "Ziel in ca. \(years) J. \(remainder) M. erreicht"
    }

    private var actions: some View {
        HStack(spacing: 12) {
            actionButton(title: "Einzahlen", icon: "arrow.down.circle.fill") {
                transactionSheet = .deposit
            }
            actionButton(title: "Auszahlen", icon: "arrow.up.circle.fill") {
                transactionSheet = .withdraw
            }
            actionButton(title: "Transfer", icon: "arrow.left.arrow.right.circle.fill") {
                transactionSheet = .transfer
            }
        }
    }

    private func actionButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(accent.opacity(0.12))
            )
            .foregroundStyle(accent)
        }
        .buttonStyle(.plain)
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Verlauf")
                .font(.headline)
                .padding(.horizontal, 4)
            let transactions = viewModel?.transactions(for: pot) ?? []
            if transactions.isEmpty {
                Text("Noch keine Transaktionen.")
                    .font(.subheadline)
                    .foregroundStyle(Color.seedTextMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.seedCard)
                    )
            } else {
                VStack(spacing: 0) {
                    ForEach(transactions) { tx in
                        TransactionHistoryRow(
                            transaction: tx,
                            signedAmount: viewModel?.signedAmount(for: tx, relativeTo: pot) ?? 0,
                            counterpartName: viewModel?.counterpartName(for: tx, relativeTo: pot)
                        )
                        .padding(.horizontal, 12)
                        if tx.id != transactions.last?.id {
                            Divider().padding(.leading, 56)
                        }
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.seedCard)
                )
            }
        }
    }
}
