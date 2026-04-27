import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \DreamEntry.date, ascending: false)], animation: .default)
    private var entries: FetchedResults<DreamEntry>
    @State private var showNewDream = false

    @AppStorage("userName") private var userName = "Dreamer"
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("\(greeting), \(userName) 🌙")
                            .font(.system(.title2, design: .rounded).bold())
                            .foregroundStyle(.white)
                            .padding(.top, 8)

                        NavigationLink(destination: NewDreamView()) {
                            HStack {
                                Image(systemName: "moon.stars.fill")
                                    .font(.title2)
                                    .foregroundStyle(.yellow)
                                VStack(alignment: .leading) {
                                    Text("Log last night's dream")
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(.white)
                                    Text("Before you forget it")
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.4))
                            }
                            .padding()
                            .background(LinearGradient(colors: [Color(hex: "7B5EA7"), Color(hex: "1A2B3C")], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(16)
                        }

                        if entries.isEmpty {
                            ContentUnavailableView {
                                Label("Record Your First Dream", systemImage: "moon.stars.fill")
                                    .symbolRenderingMode(.multicolor)
                                    .font(.system(.title3, design: .rounded).bold())
                            } description: {
                                Text("Every dream holds a message. Record yours before it fades.")
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.7))
                            } actions: {
                                NavigationLink(destination: NewDreamView()) {
                                    Text("Record Dream")
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(.black)
                                        .padding(.horizontal, 24).padding(.vertical, 12)
                                        .background(Color.yellow)
                                        .cornerRadius(12)
                                }
                            }
                            .padding(.top, 40)
                        } else {
                            Text("Recent Dreams")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(.white.opacity(0.8))
                            ForEach(Array(entries.prefix(3))) { entry in
                                NavigationLink(destination: EntryDetailView(entry: entry)) {
                                    DreamRowView(entry: entry)
                                        .padding()
                                        .background(Color(hex: "1A2B3C"))
                                        .cornerRadius(14)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("DreamLens AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
