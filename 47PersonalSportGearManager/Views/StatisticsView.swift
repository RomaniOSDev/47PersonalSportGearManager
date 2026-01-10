//
//  StatisticsView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Overview Cards
                        OverviewSection(viewModel: viewModel)
                        
                        // Category Distribution
                        CategoryDistributionSection(viewModel: viewModel)
                        
                        // Condition Distribution
                        ConditionDistributionSection(viewModel: viewModel)
                        
                        // Most Used Items
                        MostUsedSection(viewModel: viewModel)
                        
                        // Usage Trends
                        UsageTrendsSection(viewModel: viewModel)
                    }
                    .padding()
                }
            }
            .navigationTitle("Statistics")
            .onAppear {
                viewModel.loadData()
            }
        }
    }
}

struct OverviewSection: View {
    @ObservedObject var viewModel: StatisticsViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Overview")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appDarkText)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Total Items",
                    value: "\(viewModel.totalItems)",
                    icon: "square.grid.2x2",
                    color: .appAccent
                )
                
                StatCard(
                    title: "Total Distance",
                    value: String(format: "%.0f km", viewModel.totalUsageDistance),
                    icon: "figure.run",
                    color: .green
                )
            }
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Total Hours",
                    value: String(format: "%.0f h", viewModel.totalUsageHours),
                    icon: "clock",
                    color: .orange
                )
                
                StatCard(
                    title: "Avg Distance",
                    value: String(format: "%.0f km", viewModel.averageUsageDistance),
                    icon: "chart.bar",
                    color: .purple
                )
            }
        }
    }
}

struct StatCard: View {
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
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appDarkText)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct CategoryDistributionSection: View {
    @ObservedObject var viewModel: StatisticsViewModel
    
    var body: some View {
        DetailSectionCard(title: "Items by Category") {
            VStack(spacing: 12) {
                ForEach(viewModel.itemsByCategory, id: \.category) { item in
                    if item.count > 0 {
                        CategoryStatRow(category: item.category, count: item.count, total: viewModel.totalItems)
                    }
                }
            }
        }
    }
}

struct CategoryStatRow: View {
    let category: GearCategory
    let count: Int
    let total: Int
    
    var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(count) / Double(total) * 100
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(.appAccent)
                    .frame(width: 24)
                
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appDarkText)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appDarkText)
                
                Text("(\(String(format: "%.0f", percentage))%)")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.appAccent.opacity(0.1))
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    Rectangle()
                        .fill(Color.appAccent)
                        .frame(width: geometry.size.width * CGFloat(percentage) / 100, height: 6)
                        .cornerRadius(3)
                }
            }
            .frame(height: 6)
        }
    }
}

struct ConditionDistributionSection: View {
    @ObservedObject var viewModel: StatisticsViewModel
    
    var body: some View {
        DetailSectionCard(title: "Items by Condition") {
            VStack(spacing: 12) {
                ForEach(viewModel.itemsByCondition, id: \.condition) { item in
                    if item.count > 0 {
                        HStack {
                            Circle()
                                .fill(item.condition.color)
                                .frame(width: 12, height: 12)
                            
                            Text(item.condition.rawValue)
                                .font(.system(size: 14))
                                .foregroundColor(.appDarkText)
                            
                            Spacer()
                            
                            Text("\(item.count)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.appDarkText)
                        }
                    }
                }
            }
        }
    }
}

struct MostUsedSection: View {
    @ObservedObject var viewModel: StatisticsViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            DetailSectionCard(title: "Most Used by Distance") {
                if viewModel.mostUsedByDistance.isEmpty {
                    Text("No usage data available")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.mostUsedByDistance.enumerated()), id: \.element.id) { index, gear in
                            MostUsedRow(
                                rank: index + 1,
                                gear: gear,
                                value: String(format: "%.0f km", gear.totalUsageDistance),
                                icon: "figure.run"
                            )
                        }
                    }
                }
            }
            
            DetailSectionCard(title: "Most Used by Hours") {
                if viewModel.mostUsedByHours.isEmpty {
                    Text("No usage data available")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.mostUsedByHours.enumerated()), id: \.element.id) { index, gear in
                            MostUsedRow(
                                rank: index + 1,
                                gear: gear,
                                value: String(format: "%.0f h", gear.totalUsageHours),
                                icon: "clock"
                            )
                        }
                    }
                }
            }
        }
    }
}

struct MostUsedRow: View {
    let rank: Int
    let gear: Gear
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Text("\(rank)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.appAccent)
                .frame(width: 30)
            
            Image(systemName: gear.category.icon)
                .foregroundColor(.appAccent)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gear.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appDarkText)
                
                if !gear.brand.isEmpty {
                    Text(gear.brand)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.appDarkText)
        }
    }
}

struct UsageTrendsSection: View {
    @ObservedObject var viewModel: StatisticsViewModel
    
    var body: some View {
        DetailSectionCard(title: "Usage Trends") {
            if viewModel.usageDataPoints.isEmpty {
                Text("No trend data available")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(viewModel.usageDataPoints.enumerated()), id: \.offset) { _, point in
                        HStack {
                            Text(formatDate(point.date))
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            
                            Spacer()
                            
                            if point.distance > 0 {
                                Label(String(format: "%.0f km", point.distance), systemImage: "figure.run")
                                    .font(.system(size: 12))
                                    .foregroundColor(.appDarkText)
                            }
                            
                            if point.hours > 0 {
                                Label(String(format: "%.0f h", point.hours), systemImage: "clock")
                                    .font(.system(size: 12))
                                    .foregroundColor(.appDarkText)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

#Preview {
    StatisticsView()
}
