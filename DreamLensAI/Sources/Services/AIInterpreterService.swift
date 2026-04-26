import Foundation

struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let maxTokens: Int
    let temperature: Double

    enum CodingKeys: String, CodingKey {
        case model, messages
        case maxTokens = "max_tokens"
        case temperature
    }
}

struct OpenAIResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable { let content: String }
        let message: Message
    }
    let choices: [Choice]
}

class AIInterpreterService: ObservableObject {
    static let shared = AIInterpreterService()
    private let apiURL = URL(string: "https://api.openai.com/v1/chat/completions")!

    func interpretDream(
        dreamText: String,
        emotion: DreamEmotion,
        isLucid: Bool,
        userName: String,
        apiKey: String
    ) async throws -> DreamInterpretationResult {
        let system = """
        You are Luna, a warm and insightful dream guide blending Jungian psychology with intuitive wisdom.
        The dreamer's name is \(userName). Emotion felt: \(emotion.displayName). Lucid: \(isLucid).

        Respond in valid JSON only:
        {
          "symbols": [{"symbol": "string", "meaning": "string"}],
          "emotionalTheme": "string",
          "personalMessage": "string",
          "fullInterpretation": "string (200-300 words)"
        }

        Extract 3-5 key symbols. Make personalMessage feel like a trusted friend's insight.
        Never give medical advice. Frame as reflection, not certainty.
        """

        let request = OpenAIRequest(
            model: "gpt-4o-mini",
            messages: [
                OpenAIMessage(role: "system", content: system),
                OpenAIMessage(role: "user", content: "My dream: \(dreamText)")
            ],
            maxTokens: 600,
            temperature: 0.8
        )

        var urlRequest = URLRequest(url: apiURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, _) = try await URLSession.shared.data(for: urlRequest)
        let response = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        let content = response.choices.first?.message.content ?? "{}"

        guard let jsonData = content.data(using: .utf8) else {
            throw URLError(.cannotParseResponse)
        }
        return try JSONDecoder().decode(DreamInterpretationResult.self, from: jsonData)
    }
}
