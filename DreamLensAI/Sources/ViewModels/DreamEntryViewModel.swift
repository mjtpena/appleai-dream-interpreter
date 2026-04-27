import Foundation
import CoreData
import UIKit

@MainActor
class DreamEntryViewModel: ObservableObject {
    @Published var content = ""
    @Published var emotion: DreamEmotion = .peace
    @Published var isLucid = false
    @Published var isInterpreting = false
    @Published var interpretation: DreamInterpretationResult?
    @Published var error: String?

    private let context: NSManagedObjectContext
    private let apiService = AIInterpreterService.shared

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    var canInterpret: Bool { content.count >= 20 }

    func interpretDream() async {
        guard canInterpret else { return }
        isInterpreting = true
        defer { isInterpreting = false }
        error = nil

        let userName = UserDefaults.standard.string(forKey: "userName") ?? "Friend"
        let apiKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""

        do {
            let result = try await apiService.interpretDream(
                dreamText: content,
                emotion: emotion,
                isLucid: isLucid,
                userName: userName,
                apiKey: apiKey
            )
            interpretation = result
            await saveDream(with: result)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            self.error = error.localizedDescription
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }

    private func saveDream(with result: DreamInterpretationResult) async {
        let entry = DreamEntry(context: context)
        entry.id = UUID()
        entry.date = Date()
        entry.content = content
        entry.emotionTag = emotion.rawValue
        entry.isLucid = isLucid
        entry.title = String(content.split(separator: " ").prefix(6).joined(separator: " "))

        let interp = DreamInterpretation(context: context)
        interp.id = UUID()
        interp.emotionalTheme = result.emotionalTheme
        interp.personalMessage = result.personalMessage
        interp.fullText = result.fullInterpretation
        if let symbolsData = try? JSONEncoder().encode(result.symbols) {
            interp.symbolsJSON = String(data: symbolsData, encoding: .utf8)
        }
        entry.interpretation = interp

        do {
            try context.save()
        } catch {
            self.error = "Failed to save dream: \(error.localizedDescription)"
        }
    }
}
