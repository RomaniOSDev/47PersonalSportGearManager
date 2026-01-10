//
//  PackingListView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct PackingListView: View {
    @StateObject private var viewModel = PackingListViewModel()
    @State private var showingNewListSheet = false
    @State private var showingAddGearSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                if viewModel.packingLists.isEmpty {
                    EmptyPackingListView {
                        showingNewListSheet = true
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(viewModel.packingLists) { list in
                                PackingListCard(
                                    list: list,
                                    viewModel: viewModel
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Packing Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewListSheet = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.appAccent)
                    }
                }
            }
            .sheet(isPresented: $showingNewListSheet) {
                NewPackingListSheet(viewModel: viewModel)
            }
        }
    }
}

struct PackingListCard: View {
    let list: PackingList
    @ObservedObject var viewModel: PackingListViewModel
    @State private var isExpanded = false
    @State private var showingAddGearSheet = false
    
    var packedCount: Int {
        list.items.filter { $0.isPacked }.count
    }
    
    var totalCount: Int {
        list.items.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(list.name)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.appDarkText)
                    
                    if totalCount > 0 {
                        Text("\(packedCount) of \(totalCount) packed")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    } else {
                        Text("No items")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Button(action: { isExpanded.toggle() }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.appAccent)
                }
            }
            .padding()
            
            // Progress Bar
            if totalCount > 0 {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.appAccent.opacity(0.1))
                            .frame(height: 4)
                        
                        Rectangle()
                            .fill(Color.appAccent)
                            .frame(width: geometry.size.width * CGFloat(packedCount) / CGFloat(totalCount), height: 4)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
            
            // Items List
            if isExpanded {
                VStack(spacing: 12) {
                    if list.items.isEmpty {
                        Text("No items in this list")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .padding()
                    } else {
                        ForEach(list.items) { item in
                            if let gear = viewModel.getGear(for: item) {
                                PackingListItemRow(
                                    gear: gear,
                                    item: item,
                                    list: list,
                                    viewModel: viewModel
                                )
                            }
                        }
                    }
                    
                    Button(action: {
                        viewModel.selectedList = list
                        showingAddGearSheet = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Gear")
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.appAccent)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.appAccent.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .sheet(isPresented: $showingAddGearSheet) {
            AddGearToListSheet(list: list, viewModel: viewModel)
        }
    }
}

struct PackingListItemRow: View {
    let gear: Gear
    let item: PackingListItem
    let list: PackingList
    @ObservedObject var viewModel: PackingListViewModel
    
    var body: some View {
        HStack {
            Button(action: {
                viewModel.togglePackedStatus(for: item, in: list)
            }) {
                Image(systemName: item.isPacked ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isPacked ? .appAccent : .gray)
                    .font(.system(size: 24))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gear.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.appDarkText)
                    .strikethrough(item.isPacked)
                
                Text(gear.category.rawValue)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Image(systemName: gear.category.icon)
                .foregroundColor(.appAccent.opacity(0.6))
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

struct EmptyPackingListView: View {
    let onCreateNew: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "suitcase")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.3))
            
            Text("No Packing Lists")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.appDarkText)
            
            Text("Create your first packing list for your next trip")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: onCreateNew) {
                Text("Create New List")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Color.appAccent)
                    .cornerRadius(12)
            }
        }
    }
}

struct NewPackingListSheet: View {
    @ObservedObject var viewModel: PackingListViewModel
    @Environment(\.dismiss) var dismiss
    @State private var listName: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("List Name") {
                    TextField("Enter list name", text: $listName)
                }
            }
            .navigationTitle("New Packing List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        if !listName.isEmpty {
                            viewModel.createNewList(name: listName)
                            dismiss()
                        }
                    }
                    .disabled(listName.isEmpty)
                }
            }
        }
    }
}

struct AddGearToListSheet: View {
    let list: PackingList
    @ObservedObject var viewModel: PackingListViewModel
    @Environment(\.dismiss) var dismiss
    
    var availableGear: [Gear] {
        let existingIds = Set(list.items.map { $0.gearId })
        return viewModel.availableGear.filter { !existingIds.contains($0.id) }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                if availableGear.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 64))
                            .foregroundColor(.gray.opacity(0.3))
                        
                        Text("All gear added")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.appDarkText)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(availableGear) { gear in
                                Button(action: {
                                    viewModel.addGearToList(gear, to: list)
                                    dismiss()
                                }) {
                                    HStack {
                                        ZStack {
                                            Circle()
                                                .fill(Color.appAccent.opacity(0.1))
                                                .frame(width: 50, height: 50)
                                            
                                            Image(systemName: gear.category.icon)
                                                .foregroundColor(.appAccent)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(gear.name)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.appDarkText)
                                            
                                            if !gear.brand.isEmpty {
                                                Text(gear.brand)
                                                    .font(.system(size: 14))
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundColor(.appAccent)
                                    }
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Add Gear")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    PackingListView()
}
