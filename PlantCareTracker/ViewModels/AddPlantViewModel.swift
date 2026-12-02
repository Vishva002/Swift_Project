
import Foundation
import SwiftData
import Combine

@MainActor
class AddPlantViewModel: ObservableObject {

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

    // MARK: - Error Message

    @Published var errorMessage: String = ""

    // MARK: - Image Selection

    func setImageData(_ data: Data) {
        selectedImageData = data
        errorMessage = ""
    }

    // MARK: - Save Plant

    func savePlant(modelContext: ModelContext) -> Bool {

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
            errorMessage = "Please enter a plant name."
            return false
        }

        guard !trimmedType.isEmpty else {
            errorMessage = "Please enter a plant type."
            return false
        }

        let newPlant = Plant(
            name: trimmedName,
            plantType: trimmedType,
            wateringInterval: wateringInterval,
            lastWatered: lastWatered,
            imageName: "",
            imageData: selectedImageData,
            location: location,
            sunlightNeed: sunlightNeed,
            careNotes: trimmedNotes
        )

        modelContext.insert(newPlant)

        do {
            try modelContext.save()

            Task {
                let permissionGranted =
                    await NotificationService.shared.requestPermission()

                if permissionGranted {
                    NotificationService.shared.scheduleReminder(
                        for: newPlant
                    )
                }
            }

            errorMessage = ""
            return true

        } catch {
            errorMessage = "Plant saving failed: \(error.localizedDescription)"
            return false
        }
    }
}
