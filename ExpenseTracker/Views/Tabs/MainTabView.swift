//
//  MainTabView.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import SwiftUI

struct MainTabView: View {

    @StateObject private var viewModel = ExpenseViewModel()
    @EnvironmentObject var settings: UserSettings

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(viewModel: viewModel)
            }
            .tabItem { Label("Home", systemImage: "house") }

            NavigationStack {
                ExpenseListView(viewModel: viewModel)
            }
            .tabItem { Label("Expenses", systemImage: "list.bullet") }

            NavigationStack {
                AppSettingsView()
                    .environmentObject(viewModel)
            }
            .tabItem { Label("Settings", systemImage: "gear") }
        }
        .onAppear {
            viewModel.attachSettings(settings)
            viewModel.loadExpensesFromStorage()
        }
    }
}
