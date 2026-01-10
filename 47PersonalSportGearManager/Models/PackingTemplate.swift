//
//  PackingTemplate.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation

struct PackingTemplate: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String
    var categoryIds: [UUID] // IDs of gear items to include
    var icon: String
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String = "",
        categoryIds: [UUID] = [],
        icon: String = "suitcase.fill"
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.categoryIds = categoryIds
        self.icon = icon
    }
}

enum TemplateType: String, CaseIterable, Codable {
    case workout = "Workout"
    case competition = "Competition"
    case trip = "Trip"
    case training = "Training"
    case custom = "Custom"
    
    var icon: String {
        switch self {
        case .workout: return "figure.run"
        case .competition: return "trophy.fill"
        case .trip: return "airplane"
        case .training: return "dumbbell.fill"
        case .custom: return "square.fill"
        }
    }
}
