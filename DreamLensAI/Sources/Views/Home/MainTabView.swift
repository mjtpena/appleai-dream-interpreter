import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView().tabItem { Label("Home", systemImage: "moon.stars.fill") }.tag(0)
            NewDreamView().tabItem { Label("Log Dream", systemImage: "plus.circle.fill") }.tag(1)
            JournalView().tabItem { Label("Journal", systemImage: "book.fill") }.tag(2)
            InsightsView().tabItem { Label("Insights", systemImage: "chart.bar.fill") }.tag(3)
            DictionaryView().tabItem { Label("Dictionary", systemImage: "magnifyingglass") }.tag(4)
            SettingsView().tabItem { Label("Settings", systemImage: "gear") }.tag(5)
        }
        .tint(.yellow)
        .preferredColorScheme(.dark)
    }
}
