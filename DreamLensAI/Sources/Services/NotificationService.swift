import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        return granted ?? false
    }

    func scheduleDailyReminder(at hour: Int, minute: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily_dream_reminder"])

        let content = UNMutableNotificationContent()
        content.title = "Good morning 🌙"
        content.body = "Log last night's dream before you forget it."
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_dream_reminder", content: content, trigger: trigger)
        center.add(request)
    }

    func scheduleBedtimeReminder() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["bedtime_reminder"])

        let content = UNMutableNotificationContent()
        content.title = "Sweet dreams 🌙"
        content.body = "Had an interesting dream? Record it now before it fades."
        content.sound = .default

        var dc = DateComponents()
        dc.hour = 22
        dc.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
        let request = UNNotificationRequest(identifier: "bedtime_reminder", content: content, trigger: trigger)
        center.add(request)
    }
}
