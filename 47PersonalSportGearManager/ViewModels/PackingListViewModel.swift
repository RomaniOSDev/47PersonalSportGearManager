//
//  PackingListViewModel.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation
import Combine

class PackingListViewModel: ObservableObject {
    @Published var packingLists: [PackingList] = []
    @Published var selectedList: PackingList?
    @Published var availableGear: [Gear] = []
    
    private let dataManager: DataManager
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
        loadData()
    }
    
    func loadData() {
        packingLists = dataManager.getAllPackingLists()
        availableGear = dataManager.getAllGear()
    }
    
    func createNewList(name: String) {
        let newList = PackingList(name: name)
        dataManager.savePackingList(newList)
        loadData()
        selectedList = newList
    }
    
    func addGearToList(_ gear: Gear, to list: PackingList) {
        var updatedList = list
        if !updatedList.items.contains(where: { $0.gearId == gear.id }) {
            let item = PackingListItem(gearId: gear.id)
            updatedList.items.append(item)
            dataManager.savePackingList(updatedList)
            loadData()
            if selectedList?.id == updatedList.id {
                selectedList = updatedList
            }
        }
    }
    
    func togglePackedStatus(for item: PackingListItem, in list: PackingList) {
        var updatedList = list
        if let index = updatedList.items.firstIndex(where: { $0.id == item.id }) {
            updatedList.items[index].isPacked.toggle()
            dataManager.savePackingList(updatedList)
            loadData()
            if selectedList?.id == updatedList.id {
                selectedList = updatedList
            }
        }
    }
    
    func deleteList(_ list: PackingList) {
        dataManager.deletePackingList(list)
        loadData()
        if selectedList?.id == list.id {
            selectedList = nil
        }
    }
    
    func savePackingList(_ list: PackingList) {
        dataManager.savePackingList(list)
        loadData()
        selectedList = list
    }
    
    func getGear(for item: PackingListItem) -> Gear? {
        return availableGear.first { $0.id == item.gearId }
    }
}
