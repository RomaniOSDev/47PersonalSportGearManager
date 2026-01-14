//
//  SettingsView.swift
//  47PersonalSportGearManager
//
//  Created by Роман Главацкий on 10.01.2026.
//

import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @State private var showingPrivacyAlert = false
    @State private var showingTermsAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                List {
                    Section {
                        SettingsRow(
                            icon: "star.fill",
                            title: "Rate Us",
                            iconColor: .yellow
                        ) {
                            rateApp()
                        }
                        
                        SettingsRow(
                            icon: "lock.shield.fill",
                            title: "Privacy Policy",
                            iconColor: .blue
                        ) {
                            openPrivacyPolicy()
                        }
                        
                        SettingsRow(
                            icon: "doc.text.fill",
                            title: "Terms of Service",
                            iconColor: .green
                        ) {
                            openTermsOfService()
                        }
                    }
                    
                    Section {
                        HStack {
                            Spacer()
                            VStack(spacing: 8) {
                                Text("Personal Sport Gear Manager")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.appDarkText)
                                
                                Text("Version 1.0.0")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Settings")
        }
    }
    
    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/72e96694-0a2d-4e17-82da-fc0414588c37") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openTermsOfService() {
        if let url = URL(string: "https://www.termsfeed.com/live/751b6107-0f63-4ae2-b857-1551bb04d384") {
            UIApplication.shared.open(url)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let iconColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(iconColor)
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.appDarkText)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SettingsView()
}
