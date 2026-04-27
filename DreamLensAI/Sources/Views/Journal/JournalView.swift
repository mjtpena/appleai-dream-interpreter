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
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("Record Your First Dream", systemImage: "moon.stars.fill")
                            .symbolRenderingMode(.multicolor)
                            .font(.system(.title2, design: .rounded).bold())
                    } description: {
                        Text("Every dream holds a message. Record yours before it fades.")
                            .font(.system(.body, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                } else {
                    List(filtered) { entry in
                        NavigationLink(destination: EntryDetailView(entry: entry)) {
                            DreamRowView(entry: entry)
                        }
                        .listRowBackground(Color(hex: "1A2B3C"))
                    }
                    .searchable(text: $searchText, prompt: "Search your dreams")
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Dream Journal")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}

struct DreamRowView: View {
    let entry: DreamEntry

    private var symbolTags: [String] {
        guard let json = entry.interpretation?.symbolsJSON,
              let data = json.data(using: .utf8),
              let symbols = try? JSONDecoder().decode([InterpretationSymbol].self, from: data)
        else { return [] }
        return Array(symbols.prefix(3).map { $0.symbol })
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 44, height: 44)
                Text(DreamEmotion(rawValue: entry.emotionTag ?? "peace")?.emoji ?? "🌙")
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.title ?? "Untitled Dream")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(.white)
                    if entry.isLucid {
                        Text("Lucid")
                            .font(.system(.caption2, design: .rounded).bold())
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.yellow.opacity(0.2))
                            .foregroundStyle(.yellow)
                            .cornerRadius(6)
                    }
                }

                if let date = entry.date {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                }

                if let content = entry.content {
                    Text(content)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(2)
                }

                if !symbolTags.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(symbolTags, id: \.self) { tag in
                            Text("· \(tag)")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.yellow.opacity(0.8))
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct EntryDetailView: View {
    let entry: DreamEntry

    private var symbolTags: [InterpretationSymbol] {
        guard let json = entry.interpretation?.symbolsJSON,
              let data = json.data(using: .utf8),
              let symbols = try? JSONDecoder().decode([InterpretationSymbol].self, from: data)
        else { return [] }
        return symbols
    }

    var body: some View {
        ZStack {
            Color(hex: "0D1B2A").ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // Date + lucid badge
                    HStack {
                        if let date = entry.date {
                            Text(date.formatted(date: .long, time: .omitted))
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        if entry.isLucid {
                            Text("✨ Lucid Dream")
                                .font(.system(.caption, design: .rounded).bold())
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Color.yellow.opacity(0.2))
                                .foregroundStyle(.yellow)
                                .cornerRadius(8)
                        }
                    }

                    // Dream content
                    Text(entry.content ?? "")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.white)
                        .lineSpacing(4)

                    if let interp = entry.interpretation {
                        Divider().background(.white.opacity(0.2))

                        // Full interpretation — gradient card
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(LinearGradient(
                                    colors: [Color.indigo.opacity(0.35), Color.purple.opacity(0.25)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Luna's Interpretation", systemImage: "sparkles")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(.white)
                                Text(interp.fullText ?? "")
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.9))
                                    .lineSpacing(6)
                            }
                            .padding()
                        }

                        // Symbol tags from interpretation
                        if !symbolTags.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Dream Symbols")
                                    .font(.system(.subheadline, design: .rounded).bold())
                                    .foregroundStyle(.yellow)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(symbolTags) { sym in
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(sym.symbol.capitalized)
                                                    .font(.system(.caption, design: .rounded).bold())
                                                    .foregroundStyle(.yellow)
                                                Text(sym.meaning)
                                                    .font(.system(.caption2, design: .rounded))
                                                    .foregroundStyle(.white.opacity(0.8))
                                                    .lineLimit(3)
                                            }
                                            .frame(width: 130)
                                            .padding(10)
                                            .background(Color.white.opacity(0.08))
                                            .cornerRadius(10)
                                        }
                                    }
                                }
                            }
                        }

                        // Personal message
                        VStack(alignment: .leading, spacing: 8) {
                            Label("A Message for You", systemImage: "moon.stars.fill")
                                .font(.system(.subheadline, design: .rounded).bold())
                                .foregroundStyle(.yellow)
                            Text(interp.personalMessage ?? "")
                                .italic()
                                .font(.system(.body, design: .rounded))
                                .foregroundStyle(.white)
                                .lineSpacing(4)
                        }
                        .padding()
                        .background(LinearGradient(
                            colors: [Color(hex: "7B5EA7").opacity(0.3), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .cornerRadius(12)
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
