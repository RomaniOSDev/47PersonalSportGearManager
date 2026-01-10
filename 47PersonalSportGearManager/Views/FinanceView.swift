//
//  FinanceView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct FinanceView: View {
    @StateObject private var viewModel = FinanceViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Total Value Cards
                        TotalValueSection(viewModel: viewModel)
                        
                        // Cost by Category
                        CostByCategorySection(viewModel: viewModel)
                        
                        // Cost Efficiency
                        CostEfficiencySection(viewModel: viewModel)
                        
                        // Spending Trends
                        SpendingTrendsSection(viewModel: viewModel)
                        
                        // Replacement Costs
                        ReplacementCostsSection(viewModel: viewModel)
                    }
                    .padding()
                }
            }
            .navigationTitle("Finance")
            .onAppear {
                viewModel.loadData()
            }
        }
    }
}

struct TotalValueSection: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Collection Value")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appDarkText)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                FinanceCard(
                    title: "Total Value",
                    value: formatCurrency(viewModel.totalCollectionValue),
                    icon: "dollarsign.circle.fill",
                    color: .green
                )
                
                FinanceCard(
                    title: "Avg Price",
                    value: formatCurrency(viewModel.averageItemPrice),
                    icon: "chart.bar.fill",
                    color: .appAccent
                )
            }
            
            HStack(spacing: 12) {
                FinanceCard(
                    title: "Items Priced",
                    value: "\(viewModel.itemsWithPrice)",
                    icon: "tag.fill",
                    color: .orange
                )
                
                FinanceCard(
                    title: "Total Items",
                    value: "\(viewModel.gearItems.count)",
                    icon: "square.grid.2x2",
                    color: .purple
                )
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}

struct FinanceCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.appDarkText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct CostByCategorySection: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        DetailSectionCard(title: "Cost by Category") {
            if viewModel.costByCategory.isEmpty {
                Text("No price data available")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.costByCategory, id: \.category) { item in
                        CategoryCostRow(
                            category: item.category,
                            total: item.total,
                            count: item.count
                        )
                    }
                }
            }
        }
    }
}

struct CategoryCostRow: View {
    let category: GearCategory
    let total: Double
    let count: Int
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(.appAccent)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.rawValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.appDarkText)
                    
                    Text("\(count) items")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text(formatCurrency(total))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appDarkText)
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "$0"
    }
}

struct CostEfficiencySection: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            DetailSectionCard(title: "Most Cost-Effective") {
                if viewModel.mostCostEffectiveItems.isEmpty {
                    Text("No cost efficiency data available")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.mostCostEffectiveItems.enumerated()), id: \.element.id) { index, gear in
                            if let costPerKm = viewModel.costPerKilometer(for: gear) {
                                EfficiencyRow(
                                    rank: index + 1,
                                    gear: gear,
                                    costPerKm: costPerKm,
                                    isBest: true
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

struct EfficiencyRow: View {
    let rank: Int
    let gear: Gear
    let costPerKm: Double
    let isBest: Bool
    
    var body: some View {
        HStack {
            Text("\(rank)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(isBest ? .green : .orange)
                .frame(width: 30)
            
            Image(systemName: gear.category.icon)
                .foregroundColor(.appAccent)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gear.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appDarkText)
                
                Text("$\(String(format: "%.2f", costPerKm)) per km")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if let price = gear.price {
                Text(formatCurrency(price))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appDarkText)
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "$0"
    }
}

struct SpendingTrendsSection: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        DetailSectionCard(title: "Spending by Month") {
            if viewModel.spendingByMonth.isEmpty {
                Text("No spending data available")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            } else {
                VStack(spacing: 12) {
                    ForEach(Array(viewModel.spendingByMonth.enumerated()), id: \.offset) { _, item in
                        HStack {
                            Text(item.month)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appDarkText)
                            
                            Spacer()
                            
                            Text("\(item.count) items")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            
                            Text(formatCurrency(item.total))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.appDarkText)
                        }
                    }
                }
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "$0"
    }
}

struct ReplacementCostsSection: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        DetailSectionCard(title: "Replacement Planning") {
            VStack(spacing: 12) {
                HStack {
                    Text("Items Needing Replacement")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.appDarkText)
                    
                    Spacer()
                    
                    Text("\(viewModel.itemsNeedingReplacement.count)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.red)
                }
                
                if viewModel.estimatedReplacementCost > 0 {
                    HStack {
                        Text("Estimated Cost")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.appDarkText)
                        
                        Spacer()
                        
                        Text(formatCurrency(viewModel.estimatedReplacementCost))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.appDarkText)
                    }
                }
                
                if !viewModel.itemsNeedingReplacement.isEmpty {
                    Divider()
                    
                    VStack(spacing: 8) {
                        ForEach(viewModel.itemsNeedingReplacement.prefix(5)) { gear in
                            HStack {
                                Image(systemName: gear.category.icon)
                                    .foregroundColor(.red.opacity(0.6))
                                    .frame(width: 24)
                                
                                Text(gear.name)
                                    .font(.system(size: 14))
                                    .foregroundColor(.appDarkText)
                                
                                Spacer()
                                
                                if let price = gear.price {
                                    Text(formatCurrency(price))
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                } else {
                    Text("All items are in good condition")
                        .font(.system(size: 14))
                        .foregroundColor(.green)
                }
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "$0"
    }
}

#Preview {
    FinanceView()
}
