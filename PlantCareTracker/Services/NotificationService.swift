
import Foundation
import UserNotifications

class NotificationService {

    static let shared = NotificationService()

    private init() { }

    // MARK: - Request Notification Permission

    func requestPermission() async -> Bool {

        let center = UNUserNotificationCenter.current()

        do {

            return try await center.requestAuthorization(
                options: [.alert, .sound, .badge]
            )

        } catch {

            print("Notification permission error: \(error)")
            return false
        }
    }

    // MARK: - Schedule Watering Reminder

    func scheduleReminder(for plant: Plant) {

        let content = UNMutableNotificationContent()

        content.title = "Time to water your \(plant.name)! 🌱"

        content.body = "Your plant needs water today. Keep it healthy!"

        content.sound = .default

        let calendar = Calendar.current

        guard let nextWateringDate = calendar.date(
            byAdding: .day,
            value: plant.wateringInterval,
            to: plant.lastWatered
        ) else {
            return
        }

        let components = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: nextWateringDate
        )

        var reminderComponents = components

        // Schedule reminder at 9 AM
        reminderComponents.hour = 9
        reminderComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: reminderComponents,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "plant-\(plant.id.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in

            if let error = error {
                print("Notification scheduling failed: \(error)")
            }
        }
    }

    // MARK: - Cancel Reminder

    func cancelReminder(for plant: Plant) {

        let identifier = "plant-\(plant.id.uuidString)"

        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )
    }
}
