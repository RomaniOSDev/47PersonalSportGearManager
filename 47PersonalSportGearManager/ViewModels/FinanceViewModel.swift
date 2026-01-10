//
//  FinanceViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class FinanceViewModel: ObservableObject {
    @Published var gearItems: [Gear] = []
    
    private let dataManager: DataManager
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
        loadData()
    }
    
    func loadData() {
        gearItems = dataManager.getAllGear()
    }
    
    // MARK: - Total Costs
    
    var totalCollectionValue: Double {
        gearItems.compactMap { $0.price }.reduce(0, +)
    }
    
    var averageItemPrice: Double {
        let itemsWithPrice = gearItems.filter { $0.price != nil }
        guard !itemsWithPrice.isEmpty else { return 0 }
        return totalCollectionValue / Double(itemsWithPrice.count)
    }
    
    var itemsWithPrice: Int {
        gearItems.filter { $0.price != nil }.count
    }
    
    // MARK: - Cost by Category
    
    var costByCategory: [(category: GearCategory, total: Double, count: Int)] {
        let grouped = Dictionary(grouping: gearItems) { $0.category }
        return GearCategory.allCases.compactMap { category in
            let items = grouped[category] ?? []
            let total = items.compactMap { $0.price }.reduce(0, +)
            guard total > 0 else { return nil }
            return (category: category, total: total, count: items.count)
        }.sorted { $0.total > $1.total }
    }
    
    // MARK: - Cost Efficiency
    
    func costPerKilometer(for gear: Gear) -> Double? {
        guard let price = gear.price, gear.totalUsageDistance > 0 else { return nil }
        return price / gear.totalUsageDistance
    }
    
    func costPerHour(for gear: Gear) -> Double? {
        guard let price = gear.price, gear.totalUsageHours > 0 else { return nil }
        return price / gear.totalUsageHours
    }
    
    var mostCostEffectiveItems: [Gear] {
        gearItems.compactMap { gear -> (gear: Gear, efficiency: Double)? in
            guard let costPerKm = costPerKilometer(for: gear) else { return nil }
            return (gear: gear, efficiency: 1.0 / costPerKm) // Higher is better
        }.sorted { $0.efficiency > $1.efficiency }.prefix(5).map { $0.gear }
    }
    
    var leastCostEffectiveItems: [Gear] {
        gearItems.compactMap { gear -> (gear: Gear, efficiency: Double)? in
            guard let costPerKm = costPerKilometer(for: gear) else { return nil }
            return (gear: gear, efficiency: costPerKm)
        }.sorted { $0.efficiency > $1.efficiency }.prefix(5).map { $0.gear }
    }
    
    // MARK: - Spending Trends
    
    var spendingByMonth: [(month: String, total: Double, count: Int)] {
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM yyyy"
        
        let grouped = Dictionary(grouping: gearItems) { gear in
            calendar.dateInterval(of: .month, for: gear.purchaseDate)?.start ?? gear.purchaseDate
        }
        
        return grouped.map { (date, items) in
            let total = items.compactMap { $0.price }.reduce(0, +)
            return (month: dateFormatter.string(from: date), total: total, count: items.count)
        }.sorted { $0.month < $1.month }
    }
    
    // MARK: - Replacement Costs
    
    var itemsNeedingReplacement: [Gear] {
        gearItems.filter { $0.condition == .needsReplacement }
    }
    
    var estimatedReplacementCost: Double {
        itemsNeedingReplacement.compactMap { $0.price }.reduce(0, +)
    }
    
    // MARK: - Budget Planning
    
    func suggestedBudget(for category: GearCategory, basedOnAverage: Bool = true) -> Double {
        let categoryItems = gearItems.filter { $0.category == category }
        let itemsWithPrice = categoryItems.filter { $0.price != nil }
        
        guard !itemsWithPrice.isEmpty else { return 0 }
        
        if basedOnAverage {
            return itemsWithPrice.compactMap { $0.price }.reduce(0, +) / Double(itemsWithPrice.count)
        } else {
            return itemsWithPrice.compactMap { $0.price }.max() ?? 0
        }
    }
}
