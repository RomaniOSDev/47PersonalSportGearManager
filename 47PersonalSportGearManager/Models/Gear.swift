//
//  Gear.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import SwiftUI

struct Gear: Identifiable, Codable {
    let id: UUID
    var name: String
    var brand: String
    var category: GearCategory
    var purchaseDate: Date
    var price: Double?
    var barcode: String?
    var notes: String
    
    // Wear tracking
    var totalUsageHours: Double
    var totalUsageDistance: Double // in kilometers
    var lastMaintenanceDate: Date?
    var nextMaintenanceDate: Date?
    
    // Care reminders
    var lastWashDate: Date?
    var nextWashDate: Date?
    
    // Condition
    var condition: GearCondition
    
    init(
        id: UUID = UUID(),
        name: String,
        brand: String = "",
        category: GearCategory,
        purchaseDate: Date = Date(),
        price: Double? = nil,
        barcode: String? = nil,
        notes: String = "",
        totalUsageHours: Double = 0,
        totalUsageDistance: Double = 0,
        lastMaintenanceDate: Date? = nil,
        nextMaintenanceDate: Date? = nil,
        lastWashDate: Date? = nil,
        nextWashDate: Date? = nil,
        condition: GearCondition = .excellent
    ) {
        self.id = id
        self.name = name
        self.brand = brand
        self.category = category
        self.purchaseDate = purchaseDate
        self.price = price
        self.barcode = barcode
        self.notes = notes
        self.totalUsageHours = totalUsageHours
        self.totalUsageDistance = totalUsageDistance
        self.lastMaintenanceDate = lastMaintenanceDate
        self.nextMaintenanceDate = nextMaintenanceDate
        self.lastWashDate = lastWashDate
        self.nextWashDate = nextWashDate
        self.condition = condition
    }
}

enum GearCondition: String, Codable, CaseIterable {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    case needsReplacement = "Needs Replacement"
    
    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .appAccent
        case .fair: return .orange
        case .poor: return .red
        case .needsReplacement: return .red
        }
    }
}
