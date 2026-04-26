import SwiftUI
import CoreData

struct JournalView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \DreamEntry.date, ascending: false)], animation: .default)
    private var entries: FetchedResults<DreamEntry>
    @State private var searchText = ""

    var filtered: [DreamEntry] {
        guard !searchText.isEmpty else { return Array(entries) }
        return entries.filter {
            ($0.content ?? "").localizedCaseInsensitiveContains(searchText) ||
            ($0.title ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1B2A").ignoresSafeArea()
                List(filtered) { entry in
                    NavigationLink(destination: EntryDetailView(entry: entry)) {
                        DreamRowView(entry: entry)
                    }
                    .listRowBackground(Color(hex: "1A2B3C"))
                }
                .searchable(text: $searchText, prompt: "Search your dreams")
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Dream Journal")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}

struct DreamRowView: View {
    let entry: DreamEntry
    var body: some View {
        HStack(spacing: 12) {
            Text(DreamEmotion(rawValue: entry.emotionTag ?? "peace")?.emoji ?? "🌙")
                .font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title ?? "Untitled Dream").font(.headline).foregroundStyle(.white)
                Text(entry.date ?? Date(), style: .date).font(.caption).foregroundStyle(.white.opacity(0.5))
                if let content = entry.content {
                    Text(content).font(.caption).foregroundStyle(.white.opacity(0.6)).lineLimit(2)
                }
            }
        }
    }
}

struct EntryDetailView: View {
    let entry: DreamEntry
    var body: some View {
        ZStack {
            Color(hex: "0D1B2A").ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(entry.date ?? Date(), style: .date).font(.caption).foregroundStyle(.white.opacity(0.5))
                    Text(entry.content ?? "").foregroundStyle(.white)
                    if let interp = entry.interpretation {
                        Divider().background(.white.opacity(0.2))
                        Text("Luna's Interpretation").font(.headline).foregroundStyle(.yellow)
                        Text(interp.fullText ?? "").foregroundStyle(.white.opacity(0.9))
                    }
                }
                .padding()
            }
        }
        .navigationTitle(entry.title ?? "Dream")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .preferredColorScheme(.dark)
    }
}
