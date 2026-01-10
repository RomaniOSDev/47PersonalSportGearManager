//
//  StatisticsViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class StatisticsViewModel: ObservableObject {
    @Published var gearItems: [Gear] = []
    
    private let dataManager: DataManager
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
        loadData()
    }
    
    func loadData() {
        gearItems = dataManager.getAllGear()
    }
    
    // MARK: - Usage Statistics
    
    var totalItems: Int {
        gearItems.count
    }
    
    var totalUsageDistance: Double {
        gearItems.reduce(0) { $0 + $1.totalUsageDistance }
    }
    
    var totalUsageHours: Double {
        gearItems.reduce(0) { $0 + $1.totalUsageHours }
    }
    
    var averageUsageDistance: Double {
        guard !gearItems.isEmpty else { return 0 }
        return totalUsageDistance / Double(gearItems.count)
    }
    
    var averageUsageHours: Double {
        guard !gearItems.isEmpty else { return 0 }
        return totalUsageHours / Double(gearItems.count)
    }
    
    // MARK: - Category Statistics
    
    var itemsByCategory: [(category: GearCategory, count: Int)] {
        let grouped = Dictionary(grouping: gearItems) { $0.category }
        return GearCategory.allCases.map { category in
            (category: category, count: grouped[category]?.count ?? 0)
        }
    }
    
    // MARK: - Condition Statistics
    
    var itemsByCondition: [(condition: GearCondition, count: Int)] {
        let grouped = Dictionary(grouping: gearItems) { $0.condition }
        return GearCondition.allCases.map { condition in
            (condition: condition, count: grouped[condition]?.count ?? 0)
        }
    }
    
    // MARK: - Most Used Items
    
    var mostUsedByDistance: [Gear] {
        gearItems.sorted { $0.totalUsageDistance > $1.totalUsageDistance }.prefix(5).map { $0 }
    }
    
    var mostUsedByHours: [Gear] {
        gearItems.sorted { $0.totalUsageHours > $1.totalUsageHours }.prefix(5).map { $0 }
    }
    
    // MARK: - Wear Rate Analysis
    
    func wearRate(for gear: Gear) -> Double {
        guard gear.totalUsageDistance > 0 else { return 0 }
        // Simple wear rate: condition value / distance
        let conditionValue: Double
        switch gear.condition {
        case .excellent: conditionValue = 5.0
        case .good: conditionValue = 4.0
        case .fair: conditionValue = 3.0
        case .poor: conditionValue = 2.0
        case .needsReplacement: conditionValue = 1.0
        }
        return conditionValue / gear.totalUsageDistance * 1000 // per 1000 km
    }
    
    // MARK: - Usage Trends
    
    var usageDataPoints: [(date: Date, distance: Double, hours: Double)] {
        // Group by purchase date for trend analysis
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: gearItems) { gear in
            calendar.startOfDay(for: gear.purchaseDate)
        }
        
        return grouped.map { (date, items) in
            let totalDistance = items.reduce(0) { $0 + $1.totalUsageDistance }
            let totalHours = items.reduce(0) { $0 + $1.totalUsageHours }
            return (date: date, distance: totalDistance, hours: totalHours)
        }.sorted { $0.date < $1.date }
    }
}
