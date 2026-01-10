//
//  GearCategory.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation

enum GearCategory: String, CaseIterable, Identifiable, Codable {
    case footwear = "Footwear"
    case clothing = "Clothing"
    case accessories = "Accessories"
    case equipment = "Equipment"
    case protection = "Protection"
    case other = "Other"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .footwear: return "shoe.fill"
        case .clothing: return "tshirt.fill"
        case .accessories: return "bag.fill"
        case .equipment: return "sportscourt.fill"
        case .protection: return "shield.fill"
        case .other: return "square.fill"
        }
    }
}
