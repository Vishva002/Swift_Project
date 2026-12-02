
import Foundation
import Combine

@MainActor
class DashboardViewModel: ObservableObject {

    // MARK: - Needs Water Count

    func needsWaterCount(for plants: [Plant]) -> Int {

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return plants.filter { plant in

            guard plant.wateringInterval >= 0,
                  let nextDate = calendar.date(
                    byAdding: .day,
                    value: plant.wateringInterval,
                    to: plant.lastWatered
                  ) else {
                return false
            }

            return calendar.startOfDay(for: nextDate) <= today
        }.count
    }

    // MARK: - Watered Recently Count

    func wateredRecentlyCount(for plants: [Plant]) -> Int {

        let now = Date()
        let calendar = Calendar.current

        guard let sevenDaysAgo = calendar.date(
            byAdding: .day,
            value: -7,
            to: now
        ) else {
            return 0
        }

        return plants.filter { plant in
            plant.lastWatered >= sevenDaysAgo &&
            plant.lastWatered <= now
        }.count
    }

    // MARK: - Recently Added Count

    func recentlyAddedCount(for plants: [Plant]) -> Int {

        let now = Date()
        let calendar = Calendar.current

        guard let sevenDaysAgo = calendar.date(
            byAdding: .day,
            value: -7,
            to: now
        ) else {
            return 0
        }

        return plants.filter { plant in
            plant.createdAt >= sevenDaysAgo &&
            plant.createdAt <= now
        }.count
    }
}
