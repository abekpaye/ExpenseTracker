//
//  ExpenseTrackerApp.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import SwiftUI
import FirebaseCore

@main
struct ExpenseTrackerApp: App {

    @StateObject private var settings = UserSettings()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .preferredColorScheme(settings.isDarkMode ? .dark : .light)
        }
    }
}
