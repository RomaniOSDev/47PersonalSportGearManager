//
//  PackingList.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import Foundation

struct PackingList: Identifiable, Codable {
    let id: UUID
    var name: String
    var items: [PackingListItem]
    var createdDate: Date
    var tripDate: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        items: [PackingListItem] = [],
        createdDate: Date = Date(),
        tripDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.createdDate = createdDate
        self.tripDate = tripDate
    }
}

struct PackingListItem: Identifiable, Codable {
    let id: UUID
    var gearId: UUID
    var isPacked: Bool
    
    init(
        id: UUID = UUID(),
        gearId: UUID,
        isPacked: Bool = false
    ) {
        self.id = id
        self.gearId = gearId
        self.isPacked = isPacked
    }
}
