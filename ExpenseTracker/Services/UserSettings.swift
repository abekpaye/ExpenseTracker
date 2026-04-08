//
//  UserSettings.swift
//  ExpenseTracker
//
//  Created by DMR on 08.02.2026.
//

import SwiftUI
import Combine

final class UserSettings: ObservableObject {

    @AppStorage("currency") var currency: String = "USD"
    @AppStorage("monthlyLimit") var monthlyLimit: Double = 1000
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
}

