//
//  GearDetailView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct GearDetailView: View {
    @StateObject private var viewModel: GearDetailViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showingDeleteAlert = false
    @State private var showingUsageSheet = false
    
    init(gear: Gear) {
        _viewModel = StateObject(wrappedValue: GearDetailViewModel(gear: gear))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header Card
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.appAccent.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: viewModel.gear.category.icon)
                            .font(.system(size: 48))
                            .foregroundColor(.appAccent)
                    }
                    
                    Text(viewModel.gear.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.appDarkText)
                    
                    if !viewModel.gear.brand.isEmpty {
                        Text(viewModel.gear.brand)
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                    }
                    
                    ConditionBadge(condition: viewModel.gear.condition)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                // Usage Statistics
                DetailSectionCard(title: "Usage Statistics") {
                    VStack(spacing: 16) {
                        StatRow(icon: "figure.run", title: "Total Distance", value: "\(Int(viewModel.gear.totalUsageDistance)) km")
                        StatRow(icon: "clock", title: "Total Hours", value: "\(Int(viewModel.gear.totalUsageHours)) h")
                        
                        Button(action: { showingUsageSheet = true }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Usage")
                            }
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.appAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.appAccent.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
                
                // Maintenance & Care
                DetailSectionCard(title: "Maintenance & Care") {
                    VStack(spacing: 16) {
                        if let lastMaintenance = viewModel.gear.lastMaintenanceDate {
                            StatRow(icon: "wrench.and.screwdriver", title: "Last Maintenance", value: formatDate(lastMaintenance))
                        }
                        
                        if let nextMaintenance = viewModel.gear.nextMaintenanceDate {
                            StatRow(icon: "calendar", title: "Next Maintenance", value: formatDate(nextMaintenance))
                        }
                        
                        if let lastWash = viewModel.gear.lastWashDate {
                            StatRow(icon: "drop.fill", title: "Last Wash", value: formatDate(lastWash))
                        }
                        
                        if let nextWash = viewModel.gear.nextWashDate {
                            StatRow(icon: "calendar.badge.clock", title: "Next Wash", value: formatDate(nextWash))
                        }
                    }
                }
                
                // Purchase Info
                if viewModel.gear.price != nil || !viewModel.gear.notes.isEmpty {
                    DetailSectionCard(title: "Additional Information") {
                        VStack(alignment: .leading, spacing: 16) {
                            if let price = viewModel.gear.price {
                                StatRow(icon: "dollarsign.circle", title: "Price", value: String(format: "%.2f", price))
                            }
                            
                            if !viewModel.gear.notes.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Notes")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.appDarkText)
                                    Text(viewModel.gear.notes)
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                            }
                            
                            StatRow(icon: "calendar", title: "Purchase Date", value: formatDate(viewModel.gear.purchaseDate))
                        }
                    }
                }
                
                // Condition Picker
                DetailSectionCard(title: "Update Condition") {
                    Picker("Condition", selection: Binding(
                        get: { viewModel.gear.condition },
                        set: { viewModel.updateCondition($0) }
                    )) {
                        ForEach(GearCondition.allCases, id: \.self) { condition in
                            Text(condition.rawValue).tag(condition)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Delete Button
                Button(action: { showingDeleteAlert = true }) {
                    Text("Delete Gear")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Gear Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Gear", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                viewModel.deleteGear()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this gear item? This action cannot be undone.")
        }
        .sheet(isPresented: $showingUsageSheet) {
            AddUsageView(viewModel: viewModel)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.appAccent)
                .frame(width: 24)
            
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.appDarkText)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.appDarkText)
        }
    }
}

struct DetailSectionCard<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.appDarkText)
            
            content
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct AddUsageView: View {
    @ObservedObject var viewModel: GearDetailViewModel
    @Environment(\.dismiss) var dismiss
    @State private var hours: String = ""
    @State private var distance: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Usage") {
                    TextField("Hours", text: $hours)
                        .keyboardType(.decimalPad)
                    
                    TextField("Distance (km)", text: $distance)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Add Usage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let h = Double(hours) ?? 0
                        let d = Double(distance) ?? 0
                        viewModel.updateUsage(hours: h, distance: d)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationView {
        GearDetailView(gear: Gear(
            name: "Running Shoes",
            brand: "Nike",
            category: .footwear,
            totalUsageHours: 120,
            totalUsageDistance: 500
        ))
    }
}
