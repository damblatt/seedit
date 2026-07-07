import SwiftUI
import SwiftData

private enum RootTab: Hashable {
    case dashboard
    case pots
    case tags
    case settings
}

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settingsList: [AppSettings]
    @State private var didBootstrap = false
    @State private var selectedTab: RootTab = .dashboard

    var body: some View {
        let settings = settingsList.first
        let accent = settings?.accentColor.color ?? Color.seedPrimary
        let scheme = settings?.theme.colorScheme

        return TabView(selection: $selectedTab) {
            Tab("Übersicht", systemImage: "chart.pie.fill", value: RootTab.dashboard) {
                DashboardView()
            }
            Tab(value: RootTab.pots) {
                PotsView()
            } label: {
                Label {
                    Text("Töpfe")
                } icon: {
                    selectedTab == .pots
                        ? FlowerpotTabIcon.active(accent: accent)
                        : FlowerpotTabIcon.inactive
                }
            }
            Tab("Tags", systemImage: "tag.fill", value: RootTab.tags) {
                TagsView()
            }
            Tab("Einstellungen", systemImage: "gearshape", value: RootTab.settings) {
                SettingsView()
            }
        }
        .tint(accent)
        .environment(\.seedAccent, accent)
        .preferredColorScheme(scheme)
        .task {
            guard !didBootstrap else { return }
            await bootstrap()
            didBootstrap = true
        }
    }

    private func bootstrap() async {
        let budgetService = BudgetService(modelContext: modelContext)
        do {
            _ = try budgetService.ensureWalletExists()
            _ = try budgetService.ensureAppSettingsExists()
        } catch {
            assertionFailure("Bootstrap failed: \(error)")
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [Pot.self, Transaction.self, AppSettings.self, InterestTier.self, Tag.self], inMemory: true)
}
