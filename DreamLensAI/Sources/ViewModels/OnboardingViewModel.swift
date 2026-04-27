import Foundation
import SwiftUI

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var name = ""
    @Published var purpose = ""
    @Published var dreamFrequency = ""
    @Published var step = 0

    let purposes = ["Curiosity", "Recurring dreams", "Nightmares", "Self-discovery", "Sleep quality"]
    let frequencies = ["Every morning", "Whenever I wake", "Rarely"]

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.set(name, forKey: "userName")
        NotificationService.shared.scheduleDailyReminder(at: 8, minute: 0)
        NotificationService.shared.scheduleBedtimeReminder()
    }
}
