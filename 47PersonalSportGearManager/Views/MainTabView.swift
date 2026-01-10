//
//  MainTabView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var catalogViewModel = GearCatalogViewModel()
    
    var body: some View {
        TabView {
            GearCatalogView()
                .tabItem {
                    Label("Catalog", systemImage: "square.grid.2x2")
                }
            
            AddGearView()
                .tabItem {
                    Label("Add", systemImage: "plus.circle")
                }
            
            PackingListView()
                .tabItem {
                    Label("Packing", systemImage: "suitcase")
                }
            
            PackingTemplateView()
                .tabItem {
                    Label("Templates", systemImage: "doc.text.fill")
                }
            
            StatisticsView()
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
            
            FinanceView()
                .tabItem {
                    Label("Finance", systemImage: "dollarsign.circle.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .accentColor(.appAccent)
    }
}

#Preview {
    MainTabView()
}
