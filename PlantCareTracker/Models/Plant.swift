
import Foundation
import SwiftData

@Model
class Plant {

    var id: UUID = UUID()
    var name: String
    var plantType: String
    var wateringInterval: Int
    var lastWatered: Date
    var imageName: String
    var imageData: Data?
    var createdAt: Date = Date()

    init(
        name: String,
        plantType: String,
        wateringInterval: Int,
        lastWatered: Date,
        imageName: String,
        imageData: Data? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.plantType = plantType
        self.wateringInterval = wateringInterval
        self.lastWatered = lastWatered
        self.imageName = imageName
        self.imageData = imageData
        self.createdAt = Date()
    }
}
