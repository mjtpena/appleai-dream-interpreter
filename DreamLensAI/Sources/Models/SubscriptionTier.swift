import Foundation

enum SubscriptionTier: String, Codable {
    case free, monthly, annual, lifetime

    var isPro: Bool { self != .free }

    var monthlyEquivalent: Double {
        switch self {
        case .free: return 0
        case .monthly: return 6.99
        case .annual: return 39.99 / 12
        case .lifetime: return 0
        }
    }
}

struct InterpretationSymbol: Codable, Identifiable {
    var id: String { symbol }
    let symbol: String
    let meaning: String
}

struct DreamInterpretationResult: Codable {
    let symbols: [InterpretationSymbol]
    let emotionalTheme: String
    let personalMessage: String
    let fullInterpretation: String
}
