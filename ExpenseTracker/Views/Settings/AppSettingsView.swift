//
//  AppSettingsView.swift
//  ExpenseTracker
//
//  Created by DMR on 08.02.2026.
//

import SwiftUI

struct AppSettingsView: View {

    @EnvironmentObject var settings: UserSettings
    @EnvironmentObject var viewModel: ExpenseViewModel
    @State private var animateBonus = false

    private let currencies = ["USD", "EUR", "KZT"]

    var body: some View {
        Form {

            Section(header: Text("Preferences")) {
                Picker("Currency", selection: $settings.currency) {
                    ForEach(currencies, id: \.self) {
                        Text($0)
                    }
                }

                Toggle("Dark Mode", isOn: $settings.isDarkMode)
            }

            Section(header: Text("Monthly Limit")) {
                TextField(
                    "Limit",
                    value: $settings.monthlyLimit,
                    format: .number
                )
                .keyboardType(.decimalPad)
            }

            Section(header: Text("Bonus")) {
                Text("+ \(viewModel.bonusAmount, specifier: "%.2f")")
                    .foregroundColor(.green)
            }
        }
        .navigationTitle("Settings")
    }
}
