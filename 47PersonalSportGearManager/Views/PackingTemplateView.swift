//
//  PackingTemplateView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct PackingTemplateView: View {
    @StateObject private var viewModel = PackingTemplateViewModel()
    @StateObject private var packingViewModel = PackingListViewModel()
    @State private var showingCreateTemplate = false
    @State private var selectedTemplate: PackingTemplate?
    @State private var showingSuccessAlert = false
    @State private var showingEmptyTemplateAlert = false
    @State private var createdListName: String = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                if viewModel.templates.isEmpty {
                    EmptyTemplatesView {
                        showingCreateTemplate = true
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.templates) { template in
                                TemplateCard(
                                    template: template,
                                    viewModel: viewModel,
                                    packingViewModel: packingViewModel,
                                    showingSuccessAlert: $showingSuccessAlert,
                                    showingEmptyTemplateAlert: $showingEmptyTemplateAlert,
                                    createdListName: $createdListName
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Templates")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateTemplate = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.appAccent)
                    }
                }
            }
            .sheet(isPresented: $showingCreateTemplate) {
                CreateTemplateSheet(viewModel: viewModel)
            }
            .alert("List Created", isPresented: $showingSuccessAlert) {
                Button("OK") { }
            } message: {
                Text("Packing list '\(createdListName)' has been created successfully! You can find it in the Packing tab.")
            }
            .alert("Empty Template", isPresented: $showingEmptyTemplateAlert) {
                Button("OK") { }
            } message: {
                Text("This template doesn't contain any gear items. Please add items to the template first.")
            }
            .onAppear {
                viewModel.loadData()
                packingViewModel.loadData()
            }
        }
    }
}

struct TemplateCard: View {
    let template: PackingTemplate
    @ObservedObject var viewModel: PackingTemplateViewModel
    @ObservedObject var packingViewModel: PackingListViewModel
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false
    @Binding var showingSuccessAlert: Bool
    @Binding var showingEmptyTemplateAlert: Bool
    @Binding var createdListName: String
    
    var gearCount: Int {
        template.categoryIds.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.appAccent.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: template.icon)
                        .font(.system(size: 24))
                        .foregroundColor(.appAccent)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.name)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.appDarkText)
                    
                    if !template.description.isEmpty {
                        Text(template.description)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .lineLimit(2)
                    }
                    
                    HStack(spacing: 4) {
                        Text("\(gearCount) items")
                            .font(.system(size: 12))
                            .foregroundColor(gearCount > 0 ? .appAccent : .orange)
                        
                        if gearCount == 0 {
                            Text("(empty)")
                                .font(.system(size: 10))
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                Spacer()
            }
            
            HStack(spacing: 12) {
                Button(action: {
                    let newList = viewModel.createListFromTemplate(template)
                    if !newList.items.isEmpty {
                        packingViewModel.savePackingList(newList)
                        packingViewModel.loadData()
                        createdListName = newList.name
                        showingSuccessAlert = true
                    } else {
                        showingEmptyTemplateAlert = true
                    }
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Use Template")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(gearCount > 0 ? Color.appAccent : Color.gray)
                    .cornerRadius(8)
                }
                .disabled(gearCount == 0)
                
                Button(action: { showingEdit = true }) {
                    Image(systemName: "pencil")
                        .foregroundColor(.appAccent)
                        .padding(10)
                        .background(Color.appAccent.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Button(action: { showingDeleteAlert = true }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .padding(10)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .sheet(isPresented: $showingEdit) {
            EditTemplateSheet(template: template, viewModel: viewModel)
        }
        .alert("Delete Template", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                viewModel.deleteTemplate(template)
            }
        } message: {
            Text("Are you sure you want to delete this template?")
        }
    }
}

struct EmptyTemplatesView: View {
    let onCreateNew: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "doc.text.fill")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.3))
            
            Text("No Templates")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.appDarkText)
            
            Text("Create templates to quickly pack for different activities")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: onCreateNew) {
                Text("Create Template")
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

struct CreateTemplateSheet: View {
    @ObservedObject var viewModel: PackingTemplateViewModel
    @Environment(\.dismiss) var dismiss
    @State private var templateName: String = ""
    @State private var templateDescription: String = ""
    @State private var selectedGearIds: Set<UUID> = []
    
    var body: some View {
        NavigationView {
            Form {
                Section("Template Info") {
                    TextField("Template Name", text: $templateName)
                    TextField("Description (optional)", text: $templateDescription)
                }
                
                Section("Select Gear") {
                    if viewModel.gearItems.isEmpty {
                        Text("No gear available")
                            .foregroundColor(.gray)
                    } else {
                        ForEach(viewModel.gearItems) { gear in
                            HStack {
                                Image(systemName: gear.category.icon)
                                    .foregroundColor(.appAccent)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(gear.name)
                                        .font(.system(size: 14, weight: .medium))
                                    
                                    if !gear.brand.isEmpty {
                                        Text(gear.brand)
                                            .font(.system(size: 12))
                                            .foregroundColor(.gray)
                                    }
                                }
                                
                                Spacer()
                                
                                Image(systemName: selectedGearIds.contains(gear.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedGearIds.contains(gear.id) ? .appAccent : .gray)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedGearIds.contains(gear.id) {
                                    selectedGearIds.remove(gear.id)
                                } else {
                                    selectedGearIds.insert(gear.id)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("New Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        let template = PackingTemplate(
                            name: templateName,
                            description: templateDescription,
                            categoryIds: Array(selectedGearIds)
                        )
                        viewModel.saveTemplate(template)
                        dismiss()
                    }
                    .disabled(templateName.isEmpty || selectedGearIds.isEmpty)
                }
            }
        }
    }
}

struct EditTemplateSheet: View {
    let template: PackingTemplate
    @ObservedObject var viewModel: PackingTemplateViewModel
    @Environment(\.dismiss) var dismiss
    @State private var templateName: String
    @State private var templateDescription: String
    @State private var selectedGearIds: Set<UUID>
    
    init(template: PackingTemplate, viewModel: PackingTemplateViewModel) {
        self.template = template
        self.viewModel = viewModel
        _templateName = State(initialValue: template.name)
        _templateDescription = State(initialValue: template.description)
        _selectedGearIds = State(initialValue: Set(template.categoryIds))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Template Info") {
                    TextField("Template Name", text: $templateName)
                    TextField("Description (optional)", text: $templateDescription)
                }
                
                Section("Select Gear") {
                    if viewModel.gearItems.isEmpty {
                        Text("No gear available")
                            .foregroundColor(.gray)
                    } else {
                        ForEach(viewModel.gearItems) { gear in
                            HStack {
                                Image(systemName: gear.category.icon)
                                    .foregroundColor(.appAccent)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(gear.name)
                                        .font(.system(size: 14, weight: .medium))
                                    
                                    if !gear.brand.isEmpty {
                                        Text(gear.brand)
                                            .font(.system(size: 12))
                                            .foregroundColor(.gray)
                                    }
                                }
                                
                                Spacer()
                                
                                Image(systemName: selectedGearIds.contains(gear.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedGearIds.contains(gear.id) ? .appAccent : .gray)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedGearIds.contains(gear.id) {
                                    selectedGearIds.remove(gear.id)
                                } else {
                                    selectedGearIds.insert(gear.id)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Edit Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        var updatedTemplate = template
                        updatedTemplate.name = templateName
                        updatedTemplate.description = templateDescription
                        viewModel.updateTemplate(updatedTemplate, withGearIds: Array(selectedGearIds))
                        dismiss()
                    }
                    .disabled(templateName.isEmpty || selectedGearIds.isEmpty)
                }
            }
        }
    }
}

#Preview {
    PackingTemplateView()
}
