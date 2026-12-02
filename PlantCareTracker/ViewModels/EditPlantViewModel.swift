
import Foundation
import SwiftData
import Combine

@MainActor
class EditPlantViewModel: ObservableObject {

    // MARK: - Plant Information

    @Published var plantName: String = ""
    @Published var plantType: String = ""

    @Published var location: String = "Balcony"
    @Published var sunlightNeed: String = "Moderate"
    @Published var careNotes: String = ""

    // MARK: - Watering Information

    @Published var wateringInterval: Int = 3
    @Published var lastWatered: Date = Date()

    // MARK: - Image Information

    @Published var selectedImageData: Data? = nil

    @Published var errorMessage: String = ""

    // MARK: - Initializer

    init(plant: Plant) {

        plantName = plant.name
        plantType = plant.plantType

        location = plant.location
        sunlightNeed = plant.sunlightNeed
        careNotes = plant.careNotes

        wateringInterval = plant.wateringInterval
        lastWatered = plant.lastWatered

        selectedImageData = plant.imageData
    }

    // MARK: - Image Selection

    func setImageData(_ data: Data) {

        selectedImageData = data
        errorMessage = ""
    }

    // MARK: - Save Changes

    func saveChanges(
        plant: Plant,
        modelContext: ModelContext
    ) -> Bool {

        let trimmedName = plantName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedType = plantType.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedNotes = careNotes.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedName.isEmpty else {

            errorMessage = "Please enter plant name."
            return false
        }

        guard !trimmedType.isEmpty else {

            errorMessage = "Please enter plant type."
            return false
        }

        // Update Plant Information

        plant.name = trimmedName
        plant.plantType = trimmedType

        // Update New Properties

        plant.location = location
        plant.sunlightNeed = sunlightNeed
        plant.careNotes = trimmedNotes

        // Update Watering Information

        plant.wateringInterval = wateringInterval
        plant.lastWatered = lastWatered

        // Update Image

        plant.imageData = selectedImageData

        do {

            try modelContext.save()

            NotificationService.shared.cancelReminder(for: plant)

            NotificationService.shared.scheduleReminder(for: plant)

            errorMessage = ""
            return true

        } catch {

            errorMessage = "Unable to update plant: \(error.localizedDescription)"
            return false
        }
    }
}
