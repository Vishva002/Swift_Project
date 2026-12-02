
import Foundation
import SwiftData
import Combine

@MainActor
class PlantDetailViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var showWateredMessage = false
    @Published var errorMessage = ""

    // MARK: - Next Watering Date

    func nextWateringDate(for plant: Plant) -> Date {
        Calendar.current.date(
            byAdding: .day,
            value: plant.wateringInterval,
            to: plant.lastWatered
        ) ?? plant.lastWatered
    }

    // MARK: - Watering Status

    func wateringStatus(for plant: Plant) -> String {
        let calendar = Calendar.current

        let today = calendar.startOfDay(for: Date())

        let nextDate = calendar.startOfDay(
            for: nextWateringDate(for: plant)
        )

        if nextDate <= today {
            return "Needs Water Today"
        } else if calendar.dateComponents(
            [.day],
            from: today,
            to: nextDate
        ).day == 1 {
            return "Water Soon"
        } else {
            return "Healthy"
        }
    }

    // MARK: - Needs Water Check

    func needsWater(_ plant: Plant) -> Bool {
        let calendar = Calendar.current

        let nextDate = nextWateringDate(for: plant)

        return calendar.startOfDay(for: nextDate) <=
               calendar.startOfDay(for: Date())
    }

    // MARK: - Mark as Watered

    func markAsWatered(
        plant: Plant,
        modelContext: ModelContext
    ) {
        plant.lastWatered = Date()

        do {
            try modelContext.save()

            // Cancel previous reminder
            NotificationService.shared.cancelReminder(for: plant)

            // Schedule next reminder
            NotificationService.shared.scheduleReminder(for: plant)

            showWateredMessage = true
            errorMessage = ""

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Delete Plant

    func deletePlant(
        plant: Plant,
        modelContext: ModelContext
    ) -> Bool {

        // Cancel scheduled reminder
        NotificationService.shared.cancelReminder(for: plant)

        // Delete plant
        modelContext.delete(plant)

        do {
            try modelContext.save()

            errorMessage = ""
            return true

        } catch {
            errorMessage = "Unable to delete plant: \(error.localizedDescription)"
            return false
        }
    }
}
