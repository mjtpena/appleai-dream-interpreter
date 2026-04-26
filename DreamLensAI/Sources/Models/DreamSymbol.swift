import Foundation

struct DreamSymbol: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: SymbolCategory
    let shortMeaning: String
    let fullInterpretation: String
    let jungianAngle: String
    let sfSymbolName: String

    enum SymbolCategory: String, CaseIterable, Codable {
        case animals, people, places, actions, objects, nature, body, colors
        var displayName: String { rawValue.capitalized }
        var emoji: String {
            switch self {
            case .animals: return "🐾"
            case .people: return "👥"
            case .places: return "🏛"
            case .actions: return "⚡️"
            case .objects: return "🔮"
            case .nature: return "🌿"
            case .body: return "🫀"
            case .colors: return "🎨"
            }
        }
    }
}

enum DreamEmotion: String, CaseIterable, Codable {
    case fear, confusion, joy, peace, sadness

    var emoji: String {
        switch self {
        case .fear: return "😨"
        case .confusion: return "😕"
        case .joy: return "😊"
        case .peace: return "😌"
        case .sadness: return "😢"
        }
    }

    var displayName: String { rawValue.capitalized }

    var color: String {
        switch self {
        case .fear: return "EmotionFear"
        case .confusion: return "EmotionConfusion"
        case .joy: return "EmotionJoy"
        case .peace: return "EmotionPeace"
        case .sadness: return "EmotionSadness"
        }
    }
}
