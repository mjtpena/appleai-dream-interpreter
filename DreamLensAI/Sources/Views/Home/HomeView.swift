import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \DreamEntry.date, ascending: false)], animation: .default)
    private var entries: FetchedResults<DreamEntry>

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
                            .font(.title2.bold()).foregroundStyle(.white)
                            .padding(.top, 8)

                        NavigationLink(destination: NewDreamView()) {
                            HStack {
                                Image(systemName: "moon.stars.fill").font(.title2).foregroundStyle(.yellow)
                                VStack(alignment: .leading) {
                                    Text("Log last night's dream").font(.headline).foregroundStyle(.white)
                                    Text("Before you forget it").font(.caption).foregroundStyle(.white.opacity(0.6))
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.4))
                            }
                            .padding()
                            .background(LinearGradient(colors: [Color(hex: "7B5EA7"), Color(hex: "1A2B3C")], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(16)
                        }

                        if !entries.isEmpty {
                            Text("Recent Dreams").font(.headline).foregroundStyle(.white.opacity(0.8))
                            ForEach(Array(entries.prefix(3))) { entry in
                                NavigationLink(destination: EntryDetailView(entry: entry)) {
                                    DreamRowView(entry: entry)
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
