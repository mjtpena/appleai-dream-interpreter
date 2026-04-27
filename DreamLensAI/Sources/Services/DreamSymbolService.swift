import Foundation

class DreamSymbolService {
    static let shared = DreamSymbolService()
    private(set) var symbols: [DreamSymbol] = []
    private var symbolsByName: [String: DreamSymbol] = [:]

    private init() {
        loadSymbols()
    }

    private func loadSymbols() {
        guard let url = Bundle.main.url(forResource: "dream_symbols", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([DreamSymbol].self, from: data)
        else { return }
        symbols = decoded
        symbolsByName = Dictionary(uniqueKeysWithValues: decoded.map { ($0.name.lowercased(), $0) })
    }

    /// O(1) lookup by exact name
    func symbol(named name: String) -> DreamSymbol? {
        symbolsByName[name.lowercased()]
    }

    func symbols(for category: DreamSymbol.SymbolCategory) -> [DreamSymbol] {
        symbols.filter { $0.category == category }
    }

    func search(_ query: String) -> [DreamSymbol] {
        guard !query.isEmpty else { return symbols }
        return symbols.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.shortMeaning.localizedCaseInsensitiveContains(query)
        }
    }
}
