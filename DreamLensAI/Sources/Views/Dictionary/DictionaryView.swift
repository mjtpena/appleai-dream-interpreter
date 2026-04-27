import SwiftUI
import UIKit

struct DictionaryView: View {
    @State private var searchText = ""
    @State private var selectedCategory: DreamSymbol.SymbolCategory? = nil
    private let service = DreamSymbolService.shared

    var displayedSymbols: [DreamSymbol] {
        var symbols = service.symbols
        if let cat = selectedCategory { symbols = symbols.filter { $0.category == cat } }
        if !searchText.isEmpty { symbols = symbols.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.shortMeaning.localizedCaseInsensitiveContains(searchText) }
        }
        return symbols
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1B2A").ignoresSafeArea()
                VStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            CategoryChip(label: "All", emoji: "✨", isSelected: selectedCategory == nil) { selectedCategory = nil }
                            ForEach(DreamSymbol.SymbolCategory.allCases, id: \.self) { cat in
                                CategoryChip(label: cat.displayName, emoji: cat.emoji, isSelected: selectedCategory == cat) { selectedCategory = cat }
                            }
                        }
                        .padding()
                    }
                    List(displayedSymbols) { symbol in
                        NavigationLink(destination: SymbolDetailView(symbol: symbol)) {
                            HStack {
                                Image(systemName: symbol.sfSymbolName).foregroundStyle(.yellow).frame(width: 32)
                                VStack(alignment: .leading) {
                                    Text(symbol.name.capitalized)
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(.white)
                                    Text(symbol.shortMeaning)
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(.white.opacity(0.6))
                                        .lineLimit(1)
                                }
                            }
                        }
                        .listRowBackground(Color(hex: "1A2B3C"))
                        .simultaneousGesture(TapGesture().onEnded {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        })
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Dream Dictionary")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .searchable(text: $searchText, prompt: "Search symbols...")
        }
        .preferredColorScheme(.dark)
    }
}

struct CategoryChip: View {
    let label: String; let emoji: String; let isSelected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text("\(emoji) \(label)")
                .font(.system(.subheadline, design: .rounded))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(isSelected ? Color.yellow.opacity(0.2) : Color.white.opacity(0.08))
                .cornerRadius(20)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(isSelected ? Color.yellow : Color.clear, lineWidth: 1))
                .foregroundStyle(isSelected ? .yellow : .white)
        }
    }
}

struct SymbolDetailView: View {
    let symbol: DreamSymbol
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color(hex: "0D1B2A").ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color.indigo.opacity(0.4), Color.purple.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 140, height: 140)
                        Image(systemName: symbol.sfSymbolName)
                            .font(.system(size: 60))
                            .foregroundStyle(.yellow)
                    }
                    .padding(.top, 24)
                    .scaleEffect(appeared ? 1 : 0.7)
                    .opacity(appeared ? 1 : 0)

                    Text(symbol.name.capitalized)
                        .font(.system(.largeTitle, design: .rounded).bold())
                        .foregroundStyle(.white)

                    Text(symbol.shortMeaning)
                        .font(.system(.title3, design: .rounded))
                        .foregroundStyle(.yellow)
                        .multilineTextAlignment(.center)

                    Divider().background(.white.opacity(0.2))

                    Text(symbol.fullInterpretation)
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                        .lineSpacing(4)
                        .padding(.bottom, 8)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Jungian Perspective")
                            .font(.system(.caption, design: .rounded).bold())
                            .foregroundStyle(.yellow)
                        Text(symbol.jungianAngle)
                            .italic()
                            .font(.system(.body, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .padding()
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(12)
                }
                .padding()
            }
        }
        .navigationTitle(symbol.name.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .preferredColorScheme(.dark)
        .onAppear {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
        }
    }
}
