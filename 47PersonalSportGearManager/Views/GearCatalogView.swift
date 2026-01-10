//
//  GearCatalogView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct GearCatalogView: View {
    @StateObject private var viewModel = GearCatalogViewModel()
    @State private var showingAddGear = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    SearchBar(text: $viewModel.searchText)
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    // Category Filter
                    CategoryFilterView(selectedCategory: $viewModel.selectedCategory)
                        .padding(.vertical, 12)
                    
                    // Gear List
                    if viewModel.filteredGear.isEmpty {
                        EmptyStateView()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.filteredGear) { gear in
                                    NavigationLink(destination: GearDetailView(gear: gear)) {
                                        GearCardView(gear: gear)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Gear Catalog")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddGear = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.appAccent)
                    }
                }
            }
            .sheet(isPresented: $showingAddGear) {
                AddGearView()
            }
            .onAppear {
                viewModel.loadGear()
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search gear...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct CategoryFilterView: View {
    @Binding var selectedCategory: GearCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryChip(
                    title: "All",
                    icon: "square.grid.2x2",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(GearCategory.allCases) { category in
                    CategoryChip(
                        title: category.rawValue,
                        icon: category.icon,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = selectedCategory == category ? nil : category
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(title)
                    .font(.system(size: 14, weight: .medium))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.appAccent : Color.white)
            .foregroundColor(isSelected ? .white : .appDarkText)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
        }
    }
}

struct GearCardView: View {
    let gear: Gear
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.appAccent.opacity(0.1))
                    .frame(width: 60, height: 60)
                
                Image(systemName: gear.category.icon)
                    .font(.system(size: 24))
                    .foregroundColor(.appAccent)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(gear.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.appDarkText)
                
                if !gear.brand.isEmpty {
                    Text(gear.brand)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                HStack(spacing: 12) {
                    ConditionBadge(condition: gear.condition)
                    
                    if gear.totalUsageDistance > 0 {
                        Label("\(Int(gear.totalUsageDistance)) km", systemImage: "figure.run")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.system(size: 14))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct ConditionBadge: View {
    let condition: GearCondition
    
    var body: some View {
        Text(condition.rawValue)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(condition.color.opacity(0.2))
            .foregroundColor(condition.color)
            .cornerRadius(6)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.3))
            
            Text("No gear found")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.appDarkText)
            
            Text("Add your first item to get started")
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    GearCatalogView()
}
