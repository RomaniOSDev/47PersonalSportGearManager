//
//  GearDetailViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class GearDetailViewModel: ObservableObject {
    @Published var gear: Gear
    
    private let dataManager: DataManager
    
    init(gear: Gear, dataManager: DataManager = DataManager.shared) {
        self.gear = gear
        self.dataManager = dataManager
    }
    
    func updateUsage(hours: Double, distance: Double) {
        gear = Gear(
            id: gear.id,
            name: gear.name,
            brand: gear.brand,
            category: gear.category,
            purchaseDate: gear.purchaseDate,
            price: gear.price,
            barcode: gear.barcode,
            notes: gear.notes,
            totalUsageHours: gear.totalUsageHours + hours,
            totalUsageDistance: gear.totalUsageDistance + distance,
            lastMaintenanceDate: gear.lastMaintenanceDate,
            nextMaintenanceDate: gear.nextMaintenanceDate,
            lastWashDate: gear.lastWashDate,
            nextWashDate: gear.nextWashDate,
            condition: gear.condition
        )
        saveGear()
    }
    
    func updateMaintenanceDate(_ date: Date) {
        gear = Gear(
            id: gear.id,
            name: gear.name,
            brand: gear.brand,
            category: gear.category,
            purchaseDate: gear.purchaseDate,
            price: gear.price,
            barcode: gear.barcode,
            notes: gear.notes,
            totalUsageHours: gear.totalUsageHours,
            totalUsageDistance: gear.totalUsageDistance,
            lastMaintenanceDate: date,
            nextMaintenanceDate: gear.nextMaintenanceDate,
            lastWashDate: gear.lastWashDate,
            nextWashDate: gear.nextWashDate,
            condition: gear.condition
        )
        saveGear()
    }
    
    func updateWashDate(_ date: Date) {
        gear = Gear(
            id: gear.id,
            name: gear.name,
            brand: gear.brand,
            category: gear.category,
            purchaseDate: gear.purchaseDate,
            price: gear.price,
            barcode: gear.barcode,
            notes: gear.notes,
            totalUsageHours: gear.totalUsageHours,
            totalUsageDistance: gear.totalUsageDistance,
            lastMaintenanceDate: gear.lastMaintenanceDate,
            nextMaintenanceDate: gear.nextMaintenanceDate,
            lastWashDate: date,
            nextWashDate: gear.nextWashDate,
            condition: gear.condition
        )
        saveGear()
    }
    
    func updateCondition(_ condition: GearCondition) {
        gear = Gear(
            id: gear.id,
            name: gear.name,
            brand: gear.brand,
            category: gear.category,
            purchaseDate: gear.purchaseDate,
            price: gear.price,
            barcode: gear.barcode,
            notes: gear.notes,
            totalUsageHours: gear.totalUsageHours,
            totalUsageDistance: gear.totalUsageDistance,
            lastMaintenanceDate: gear.lastMaintenanceDate,
            nextMaintenanceDate: gear.nextMaintenanceDate,
            lastWashDate: gear.lastWashDate,
            nextWashDate: gear.nextWashDate,
            condition: condition
        )
        saveGear()
    }
    
    private func saveGear() {
        dataManager.saveGear(gear)
    }
    
    func deleteGear() {
        dataManager.deleteGear(gear)
    }
}
