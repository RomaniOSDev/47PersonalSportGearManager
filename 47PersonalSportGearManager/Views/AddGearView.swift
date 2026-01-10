//
//  AddGearView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct AddGearView: View {
    @StateObject private var viewModel = AddGearViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showingBarcodeScanner = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Basic Information
                        SectionCard(title: "Basic Information") {
                            VStack(spacing: 16) {
                                CustomTextField(title: "Name *", text: $viewModel.name)
                                
                                CustomTextField(title: "Brand", text: $viewModel.brand)
                                
                                CategoryPicker(selectedCategory: $viewModel.selectedCategory)
                                
                                DatePicker("Purchase Date", selection: $viewModel.purchaseDate, displayedComponents: .date)
                                    .foregroundColor(.appDarkText)
                            }
                        }
                        
                        // Price & Barcode
                        SectionCard(title: "Details") {
                            VStack(spacing: 16) {
                                CustomTextField(title: "Price", text: $viewModel.price, keyboardType: .decimalPad)
                                
                                HStack {
                                    CustomTextField(title: "Barcode", text: $viewModel.barcode)
                                    
                                    Button(action: { showingBarcodeScanner = true }) {
                                        Image(systemName: "barcode.viewfinder")
                                            .font(.system(size: 20))
                                            .foregroundColor(.appAccent)
                                            .padding(12)
                                            .background(Color.appAccent.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                }
                            }
                        }
                        
                        // Condition
                        SectionCard(title: "Condition") {
                            Picker("Condition", selection: $viewModel.condition) {
                                ForEach(GearCondition.allCases, id: \.self) { condition in
                                    Text(condition.rawValue).tag(condition)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        // Notes
                        SectionCard(title: "Notes") {
                            TextEditor(text: $viewModel.notes)
                                .frame(minHeight: 100)
                                .padding(8)
                                .background(Color.white)
                                .cornerRadius(8)
                        }
                        
                        // Save Button
                        Button(action: {
                            if viewModel.saveGear() {
                                dismiss()
                            }
                        }) {
                            Text("Save Gear")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.name.isEmpty ? Color.gray : Color.appAccent)
                                .cornerRadius(12)
                        }
                        .disabled(viewModel.name.isEmpty)
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Gear")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appAccent)
                }
            }
            .sheet(isPresented: $showingBarcodeScanner) {
                BarcodeScannerView(barcode: $viewModel.barcode)
            }
        }
    }
}

struct SectionCard<Content: View>: View {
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

struct CustomTextField: View {
    let title: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appDarkText)
            
            TextField("", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(12)
                .background(Color.appBackground)
                .cornerRadius(8)
                .keyboardType(keyboardType)
        }
    }
}

struct CategoryPicker: View {
    @Binding var selectedCategory: GearCategory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appDarkText)
            
            Picker("Category", selection: $selectedCategory) {
                ForEach(GearCategory.allCases) { category in
                    HStack {
                        Image(systemName: category.icon)
                        Text(category.rawValue)
                    }
                    .tag(category)
                }
            }
            .pickerStyle(.menu)
        }
    }
}

struct BarcodeScannerView: View {
    @Binding var barcode: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 80))
                    .foregroundColor(.appAccent)
                
                Text("Barcode Scanner")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.appDarkText)
                
                Text("Scanner functionality will be implemented with AVFoundation")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                TextField("Enter barcode manually", text: $barcode)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(.appAccent)
            }
            .padding()
            .navigationTitle("Scan Barcode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AddGearView()
}
