
import Foundation
import UserNotifications

class NotificationService {

    static let shared = NotificationService()

    private init() { }

    // MARK: - Request Permission

    func requestPermission() async -> Bool {

        let center = UNUserNotificationCenter.current()

        do {

            let settings = await center.notificationSettings()

            switch settings.authorizationStatus {

            case .authorized, .provisional, .ephemeral:
                return true

            case .denied:
                print("Notification permission denied.")
                return false

            case .notDetermined:

                let granted = try await center.requestAuthorization(
                    options: [.alert, .sound, .badge]
                )

                print("Notification permission granted: \(granted)")

                return granted

            @unknown default:
                return false
            }

        } catch {

            print("Notification permission error: \(error)")
            return false
        }
    }

    // MARK: - Schedule Reminder

    func scheduleReminder(for plant: Plant) {

        let center = UNUserNotificationCenter.current()

        center.getNotificationSettings { settings in

            guard settings.authorizationStatus == .authorized ||
                  settings.authorizationStatus == .provisional else {

                print("Cannot schedule: Notification permission unavailable.")
                return
            }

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

            var components = calendar.dateComponents(
                [.year, .month, .day],
                from: nextWateringDate
            )

            components.hour = 9
            components.minute = 0

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            let request = UNNotificationRequest(
                identifier: "plant-\(plant.id.uuidString)",
                content: content,
                trigger: trigger
            )

            center.add(request) { error in

                if let error = error {
                    print("Notification scheduling failed: \(error)")
                } else {
                    print("Notification scheduled successfully.")
                }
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
