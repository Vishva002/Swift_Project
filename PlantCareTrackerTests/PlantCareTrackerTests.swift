
import Testing
import Foundation
import SwiftData
@testable import PlantCareTracker

struct PlantCareTrackerTests {

    // MARK: - Test Plant Creation

    @Test func testPlantCreation() {

        let plant = Plant(
            name: "Rose",
            plantType: "Flowering",
            wateringInterval: 3,
            lastWatered: Date(),
            imageName: "rose",
            location: "Garden",
            sunlightNeed: "High",
            careNotes: "Water regularly"
        )

        #expect(plant.name == "Rose")
        #expect(plant.plantType == "Flowering")
        #expect(plant.wateringInterval == 3)
        #expect(plant.location == "Garden")
        #expect(plant.sunlightNeed == "High")
        #expect(plant.careNotes == "Water regularly")
    }

    // MARK: - Test Watering Interval

    @Test func testWateringInterval() {

        let plant = Plant(
            name: "Tulsi",
            plantType: "Herb",
            wateringInterval: 5,
            lastWatered: Date(),
            imageName: "tulsi"
        )

        #expect(plant.wateringInterval > 0)
        #expect(plant.wateringInterval == 5)
    }

    // MARK: - Test Needs Water Count

    @MainActor
    @Test func testNeedsWaterCount() {

        let viewModel = DashboardViewModel()

        let plant = Plant(
            name: "Rose",
            plantType: "Flowering",
            wateringInterval: 1,
            lastWatered: Calendar.current.date(
                byAdding: .day,
                value: -2,
                to: Date()
            )!,
            imageName: "rose"
        )

        let count = viewModel.needsWaterCount(for: [plant])

        #expect(count == 1)
    }

    // MARK: - Test Recently Watered Count

    @MainActor
    @Test func testWateredRecentlyCount() {

        let viewModel = DashboardViewModel()

        let plant = Plant(
            name: "Money Plant",
            plantType: "Indoor",
            wateringInterval: 3,
            lastWatered: Date(),
            imageName: "moneyplant"
        )

        let count = viewModel.wateredRecentlyCount(for: [plant])

        #expect(count == 1)
    }

    // MARK: - Test Recently Added Count

    @MainActor
    @Test func testRecentlyAddedCount() {

        let viewModel = DashboardViewModel()

        let plant = Plant(
            name: "Tulsi",
            plantType: "Herb",
            wateringInterval: 2,
            lastWatered: Date(),
            imageName: "tulsi"
        )

        let count = viewModel.recentlyAddedCount(for: [plant])

        #expect(count == 1)
    }
}
