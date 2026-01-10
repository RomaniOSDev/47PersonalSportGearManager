//
//  PackingTemplateViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class PackingTemplateViewModel: ObservableObject {
    @Published var templates: [PackingTemplate] = []
    @Published var gearItems: [Gear] = []
    
    private let dataManager: DataManager
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
        loadData()
    }
    
    func loadData() {
        templates = dataManager.getAllTemplates()
        gearItems = dataManager.getAllGear()
        
        // Create default templates if none exist
        if templates.isEmpty {
            createDefaultTemplates()
        }
    }
    
    func createDefaultTemplates() {
        let defaultTemplates = [
            PackingTemplate(
                name: "Running Workout",
                description: "Essential items for a running session",
                icon: TemplateType.workout.icon
            ),
            PackingTemplate(
                name: "Gym Training",
                description: "Items needed for gym training",
                icon: TemplateType.training.icon
            ),
            PackingTemplate(
                name: "Competition Day",
                description: "Everything for competition",
                icon: TemplateType.competition.icon
            ),
            PackingTemplate(
                name: "Weekend Trip",
                description: "Gear for a weekend sports trip",
                icon: TemplateType.trip.icon
            )
        ]
        
        defaultTemplates.forEach { template in
            dataManager.saveTemplate(template)
        }
        
        templates = dataManager.getAllTemplates()
    }
    
    func saveTemplate(_ template: PackingTemplate) {
        dataManager.saveTemplate(template)
        loadData()
    }
    
    func deleteTemplate(_ template: PackingTemplate) {
        dataManager.deleteTemplate(template)
        loadData()
    }
    
    func createListFromTemplate(_ template: PackingTemplate) -> PackingList {
        let matchingGear = gearItems.filter { gear in
            template.categoryIds.contains(gear.id)
        }
        
        let items = matchingGear.map { gear in
            PackingListItem(gearId: gear.id)
        }
        
        return PackingList(
            name: template.name,
            items: items
        )
    }
    
    func updateTemplate(_ template: PackingTemplate, withGearIds: [UUID]) {
        var updatedTemplate = template
        updatedTemplate.categoryIds = withGearIds
        saveTemplate(updatedTemplate)
    }
}
