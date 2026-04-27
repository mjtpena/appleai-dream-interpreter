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

enum AIInterpreterError: LocalizedError {
    case emptyResponse
    case malformedResponse(String)
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .emptyResponse: return "Luna received an empty response. Please try again."
        case .malformedResponse(let detail): return "Unexpected response format: \(detail)"
        case .missingAPIKey: return "OpenAI API key is not configured. Please add it in Settings."
        }
    }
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
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw AIInterpreterError.missingAPIKey
        }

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

        guard let content = response.choices.first?.message.content, !content.isEmpty else {
            throw AIInterpreterError.emptyResponse
        }

        // Strip markdown code fences if present
        let cleaned = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw AIInterpreterError.malformedResponse("Could not encode response as UTF-8")
        }

        do {
            return try JSONDecoder().decode(DreamInterpretationResult.self, from: jsonData)
        } catch {
            throw AIInterpreterError.malformedResponse(error.localizedDescription)
        }
    }
}
