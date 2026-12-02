
import Foundation
import UserNotifications

@MainActor
final class NotificationService {

    // MARK: - Singleton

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

        // Get plant information

        let plantID = plant.id.uuidString
        let plantName = plant.name
        let wateringInterval = plant.wateringInterval
        let lastWatered = plant.lastWatered

        let identifier = "plant-\(plantID)"

        // Calculate next watering date

        let calendar = Calendar.current

        guard let nextWateringDate = calendar.date(
            byAdding: .day,
            value: wateringInterval,
            to: lastWatered
        ) else {

            print("Unable to calculate next watering date.")
            return
        }

        // Set notification time to 9 AM

        var notificationDate = calendar.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: nextWateringDate
        ) ?? nextWateringDate

        // If the reminder time has already passed,
        // schedule it one minute from now.

        if notificationDate <= Date() {

            notificationDate = Date().addingTimeInterval(60)
        }

        // Create notification content

        let content = UNMutableNotificationContent()

        content.title = "Time to water your \(plantName)! 🌱"

        content.body = "Your plant needs water today. Keep it healthy!"

        content.sound = .default

        // Create date components

        let components = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: notificationDate
        )

        // Create notification trigger

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        // Create notification request

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        // Check permission and schedule notification

        center.getNotificationSettings { settings in

            let allowedStatuses: [UNAuthorizationStatus] = [
                .authorized,
                .provisional,
                .ephemeral
            ]

            guard allowedStatuses.contains(settings.authorizationStatus) else {

                print("Cannot schedule: Notification permission unavailable.")
                return
            }

            // Remove old pending reminder before adding new one

            center.removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )

            center.add(request) { error in

                if let error = error {

                    print("Notification scheduling failed: \(error)")

                } else {

                    print("Notification scheduled successfully for \(plantName).")
                }
            }
        }
    }

    // MARK: - Cancel Reminder

    func cancelReminder(for plant: Plant) {

        let identifier = "plant-\(plant.id.uuidString)"

        let center = UNUserNotificationCenter.current()

        // Remove pending notification

        center.removePendingNotificationRequests(
            withIdentifiers: [identifier]
        )

        // Remove already delivered notification

        center.removeDeliveredNotifications(
            withIdentifiers: [identifier]
        )

        print("Reminder cancelled for \(plant.name).")
    }
}
