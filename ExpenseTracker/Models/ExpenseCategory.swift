//
//  ExpenseCategory.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import Foundation

enum ExpenseCategory: String, CaseIterable, Codable {
    case food = "Food"
    case transport = "Transport"
    case entertainment = "Entertainment"
    case utilities = "Utilities"
    case other = "Other"

    var systemImage: String {
        switch self {
        case .food:
            return "fork.knife"
        case .transport:
            return "car.fill"
        case .entertainment:
            return "gamecontroller.fill"
        case .utilities:
            return "bolt.fill"
        case .other:
            return "questionmark.circle"
        }
    }
}

