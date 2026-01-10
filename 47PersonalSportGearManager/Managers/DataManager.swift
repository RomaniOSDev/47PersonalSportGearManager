//
//  DataManager.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var gearItems: [Gear] = []
    @Published var packingLists: [PackingList] = []
    @Published var templates: [PackingTemplate] = []
    
    private let gearKey = "SavedGearItems"
    private let packingListsKey = "SavedPackingLists"
    private let templatesKey = "SavedPackingTemplates"
    
    private init() {
        loadGear()
        loadPackingLists()
        loadTemplates()
    }
    
    // MARK: - Gear Management
    
    func getAllGear() -> [Gear] {
        return gearItems
    }
    
    func saveGear(_ gear: Gear) {
        if let index = gearItems.firstIndex(where: { $0.id == gear.id }) {
            gearItems[index] = gear
        } else {
            gearItems.append(gear)
        }
        persistGear()
    }
    
    func deleteGear(_ gear: Gear) {
        gearItems.removeAll { $0.id == gear.id }
        persistGear()
    }
    
    func getGear(by id: UUID) -> Gear? {
        return gearItems.first { $0.id == id }
    }
    
    private func loadGear() {
        if let data = UserDefaults.standard.data(forKey: gearKey),
           let decoded = try? JSONDecoder().decode([Gear].self, from: data) {
            gearItems = decoded
        }
    }
    
    private func persistGear() {
        if let encoded = try? JSONEncoder().encode(gearItems) {
            UserDefaults.standard.set(encoded, forKey: gearKey)
        }
    }
    
    // MARK: - Packing Lists Management
    
    func getAllPackingLists() -> [PackingList] {
        return packingLists
    }
    
    func savePackingList(_ list: PackingList) {
        if let index = packingLists.firstIndex(where: { $0.id == list.id }) {
            packingLists[index] = list
        } else {
            packingLists.append(list)
        }
        persistPackingLists()
    }
    
    func deletePackingList(_ list: PackingList) {
        packingLists.removeAll { $0.id == list.id }
        persistPackingLists()
    }
    
    private func loadPackingLists() {
        if let data = UserDefaults.standard.data(forKey: packingListsKey),
           let decoded = try? JSONDecoder().decode([PackingList].self, from: data) {
            packingLists = decoded
        }
    }
    
    private func persistPackingLists() {
        if let encoded = try? JSONEncoder().encode(packingLists) {
            UserDefaults.standard.set(encoded, forKey: packingListsKey)
        }
    }
    
    // MARK: - Templates Management
    
    func getAllTemplates() -> [PackingTemplate] {
        return templates
    }
    
    func saveTemplate(_ template: PackingTemplate) {
        if let index = templates.firstIndex(where: { $0.id == template.id }) {
            templates[index] = template
        } else {
            templates.append(template)
        }
        persistTemplates()
    }
    
    func deleteTemplate(_ template: PackingTemplate) {
        templates.removeAll { $0.id == template.id }
        persistTemplates()
    }
    
    private func loadTemplates() {
        if let data = UserDefaults.standard.data(forKey: templatesKey),
           let decoded = try? JSONDecoder().decode([PackingTemplate].self, from: data) {
            templates = decoded
        }
    }
    
    private func persistTemplates() {
        if let encoded = try? JSONEncoder().encode(templates) {
            UserDefaults.standard.set(encoded, forKey: templatesKey)
        }
    }
}
