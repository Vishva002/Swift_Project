
import Foundation
import SwiftData

@Model
class Plant {

    var id: UUID = UUID()

    var name: String
    var plantType: String

    // MARK: - Plant Location
    var location: String = "Balcony"

    // MARK: - Sunlight Requirement
    var sunlightNeed: String = "Moderate"

    // MARK: - Care Notes
    var careNotes: String = ""

    // MARK: - Watering Information
    var wateringInterval: Int
    var lastWatered: Date

    // MARK: - Plant Image
    var imageName: String
    var imageData: Data?

    // MARK: - Created Date
    var createdAt: Date = Date()

    // MARK: - Initializer
    init(
        name: String,
        plantType: String,
        wateringInterval: Int,
        lastWatered: Date,
        imageName: String,
        imageData: Data? = nil,
        location: String = "Balcony",
        sunlightNeed: String = "Moderate",
        careNotes: String = ""
    ) {

        self.id = UUID()
        self.name = name
        self.plantType = plantType
        self.location = location
        self.sunlightNeed = sunlightNeed
        self.careNotes = careNotes
        self.wateringInterval = wateringInterval
        self.lastWatered = lastWatered
        self.imageName = imageName
        self.imageData = imageData
        self.createdAt = Date()
    }
}
