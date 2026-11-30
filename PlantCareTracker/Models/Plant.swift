//
//  Plant.swift
//  PlantCareTracker
//
//  Created by Vishva on 30/11/26.

//
import Foundation
import SwiftData

@Model
class Plant{
    var name: String
    var plantType: String
    var wateringInterval: Int
    var lastWatered: Date
    var imageName: String
    
    init(name: String, plantType: String, wateringInterval: Int, lastWatered: Date, imageName: String) {
        self.name = name
        self.plantType = plantType
        self.wateringInterval = wateringInterval
        self.lastWatered = lastWatered
        self.imageName = imageName
    }
}
