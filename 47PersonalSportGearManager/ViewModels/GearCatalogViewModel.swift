//
//  GearCatalogViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class GearCatalogViewModel: ObservableObject {
    @Published var gearItems: [Gear] = []
    @Published var selectedCategory: GearCategory? = nil
    @Published var searchText: String = ""
    
    private var cancellables = Set<AnyCancellable>()
    private let dataManager: DataManager
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
        loadGear()
    }
    
    func loadGear() {
        gearItems = dataManager.getAllGear()
    }
    
    func deleteGear(_ gear: Gear) {
        dataManager.deleteGear(gear)
        loadGear()
    }
    
    var filteredGear: [Gear] {
        var filtered = gearItems
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.brand.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered.sorted { $0.name < $1.name }
    }
}
