//
//  AddGearViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class AddGearViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var brand: String = ""
    @Published var selectedCategory: GearCategory = .other
    @Published var purchaseDate: Date = Date()
    @Published var price: String = ""
    @Published var barcode: String = ""
    @Published var notes: String = ""
    @Published var condition: GearCondition = .excellent
    
    private let dataManager: DataManager
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
    }
    
    func saveGear() -> Bool {
        guard !name.isEmpty else { return false }
        
        let gear = Gear(
            name: name,
            brand: brand,
            category: selectedCategory,
            purchaseDate: purchaseDate,
            price: Double(price),
            barcode: barcode.isEmpty ? nil : barcode,
            notes: notes,
            condition: condition
        )
        
        dataManager.saveGear(gear)
        resetForm()
        return true
    }
    
    func resetForm() {
        name = ""
        brand = ""
        selectedCategory = .other
        purchaseDate = Date()
        price = ""
        barcode = ""
        notes = ""
        condition = .excellent
    }
}
