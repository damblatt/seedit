import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Pot.createdAt) private var pots: [Pot]

    @State private var viewModel: DashboardViewModel?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    TotalBudgetHeaderView(
                        totalBudget: viewModel?.totalBudget(pots: pots) ?? 0,
                        walletBalance: viewModel?.walletBalance(pots: pots) ?? 0,
                        boundBalance: viewModel?.boundBalance(pots: pots) ?? 0
                    )

                    MonthlyBreakdownView(
                        contributions: viewModel?.monthlyContributions(pots: pots) ?? [],
                        totalMonthly: viewModel?.totalMonthlyContribution(pots: pots) ?? 0
                    )

                    potStatesSection
                }
                .padding(20)
            }
            .background(Color.seedBackground)
            .navigationTitle("Übersicht")
            .onAppear {
                if viewModel == nil {
                    viewModel = DashboardViewModel(modelContext: modelContext)
                }
            }
        }
    }

    private var potStatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(Color.seedPrimary)
                Text("Stand")
                    .font(.headline)
                Spacer()
            }

            let userPots = viewModel?.userPotsSorted(pots: pots) ?? []
            if userPots.isEmpty {
                Text("Noch keine Töpfe angelegt.")
                    .font(.subheadline)
                    .foregroundStyle(Color.seedTextMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(spacing: 12) {
                    ForEach(userPots, id: \.persistentModelID) { pot in
                        PotStateRowView(pot: pot)
                        if pot.persistentModelID != userPots.last?.persistentModelID {
                            Divider()
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.seedCard)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 2)
        )
    }
}
