import SwiftUI
import Charts
import CoreData

struct InsightsView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \DreamEntry.date, ascending: false)], animation: .default)
    private var entries: FetchedResults<DreamEntry>
    @EnvironmentObject private var subscriptionService: SubscriptionService

    struct EmotionCount: Identifiable {
        let id = UUID()
        let emotion: String; let count: Int
    }

    var emotionCounts: [EmotionCount] {
        let grouped = Dictionary(grouping: entries, by: { $0.emotionTag ?? "unknown" })
        return grouped.map { EmotionCount(emotion: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1B2A").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        if entries.isEmpty {
                            ContentUnavailableView("No dreams logged yet", systemImage: "moon.zzz.fill",
                                description: Text("Start logging your dreams to see patterns emerge."))
                        } else {
                            VStack(alignment: .leading) {
                                Text("Dream Emotions").font(.headline).foregroundStyle(.white)
                                Chart(emotionCounts) { item in
                                    BarMark(x: .value("Count", item.count), y: .value("Emotion", item.emotion))
                                        .foregroundStyle(Color.yellow.gradient)
                                }
                                .frame(height: 200)
                                .chartXAxis { AxisMarks(values: .automatic) { AxisValueLabel().foregroundStyle(.white) } }
                                .chartYAxis { AxisMarks { AxisValueLabel().foregroundStyle(.white) } }
                            }
                            .padding()
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(16)

                            if subscriptionService.tier.isPro {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("This week's theme").font(.headline).foregroundStyle(.white)
                                    Text("Your dreams this week suggest a period of emotional processing and transition. Dreams about \(emotionCounts.first?.emotion ?? "varied themes") are most prominent.")
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                .padding()
                                .background(LinearGradient(colors: [Color(hex: "7B5EA7").opacity(0.3), Color.clear], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .cornerRadius(16)
                            } else {
                                ProLockedCard(message: "Weekly AI insights unlock with Pro")
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Insights")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}

struct ProLockedCard: View {
    let message: String
    @State private var showPaywall = false
    var body: some View {
        Button(action: { showPaywall = true }) {
            HStack {
                Image(systemName: "lock.fill").foregroundStyle(.yellow)
                Text(message).foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.4))
            }
            .padding()
            .background(Color.white.opacity(0.06))
            .cornerRadius(12)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}
