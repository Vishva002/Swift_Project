
import Foundation
import Combine

@MainActor
class PlantListViewModel: ObservableObject {

    // MARK: - Search

    @Published var searchText: String = ""

    // MARK: - Watering Status Filter

    @Published var selectedFilter: String = "All"

    let filterOptions = [
        "All",
        "Needs Water",
        "Healthy"
    ]

    // MARK: - Location Filter

    @Published var selectedLocation: String = "All"

    let locationOptions = [
        "All",
        "Balcony",
        "Living Room",
        "Garden",
        "Office"
    ]

    // MARK: - Plant Type Filter

    @Published var selectedPlantType: String = "All"

    let plantTypeOptions = [
        "All",
        "Indoor",
        "Outdoor",
        "Herb",
        "Flowering"
    ]

    // MARK: - Filtered Plants

    func filteredPlants(from plants: [Plant]) -> [Plant] {

        // Step 1: Search by name or type

        let searchFiltered = plants.filter { plant in

            searchText.isEmpty ||
            plant.name.localizedCaseInsensitiveContains(searchText) ||
            plant.plantType.localizedCaseInsensitiveContains(searchText)
        }

        // Step 2: Filter by watering status

        let statusFiltered = searchFiltered.filter { plant in

            switch selectedFilter {

            case "Needs Water":
                return needsWater(plant)

            case "Healthy":
                return !needsWater(plant)

            default:
                return true
            }
        }

        // Step 3: Filter by location

        let locationFiltered = statusFiltered.filter { plant in

            selectedLocation == "All" ||
            plant.location == selectedLocation
        }

        // Step 4: Filter by plant type

        let typeFiltered = locationFiltered.filter { plant in

            selectedPlantType == "All" ||
            plant.plantType == selectedPlantType
        }

        return typeFiltered
    }

    // MARK: - Watering Status

    func needsWater(_ plant: Plant) -> Bool {

        let calendar = Calendar.current

        guard let nextWateringDate = calendar.date(
            byAdding: .day,
            value: plant.wateringInterval,
            to: plant.lastWatered
        ) else {
            return false
        }

        return calendar.startOfDay(for: nextWateringDate) <=
               calendar.startOfDay(for: Date())
    }

    // MARK: - Empty State

    var emptyTitle: String {

        if !searchText.isEmpty {
            return "No Results Found"
        }

        if selectedFilter == "Needs Water" {
            return "No Plants Need Water"
        }

        if selectedFilter == "Healthy" {
            return "No Healthy Plants"
        }

        return "No Plants Found"
    }

    var emptyImage: String {

        selectedFilter == "Needs Water" ? "drop" : "leaf"
    }

    var emptyDescription: String {

        if !searchText.isEmpty {
            return "Try searching with another plant name or type."
        }

        if selectedFilter == "Needs Water" {
            return "All your plants are doing well!"
        }

        if selectedFilter == "Healthy" {
            return "No healthy plants found."
        }

        return "Try changing your filters or add a new plant."
    }
}
