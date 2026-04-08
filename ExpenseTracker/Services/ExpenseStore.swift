//
//  ExpenseStore.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import Foundation

final class ExpenseStore {

    static let shared = ExpenseStore()

    private let fileURL: URL

    private init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
            return
        }

        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        let appSupportURL = baseURL?.appendingPathComponent("ExpenseTracker", isDirectory: true)
        let fallbackURL = FileManager.default.temporaryDirectory.appendingPathComponent("ExpenseTracker", isDirectory: true)
        let directoryURL = appSupportURL ?? fallbackURL

        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        self.fileURL = directoryURL.appendingPathComponent("expenses.json")
    }

    func load() throws -> [Expense] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        return try decoder.decode([Expense].self, from: data)
    }

    func save(_ expenses: [Expense]) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(expenses)
        try data.write(to: fileURL, options: .atomic)
    }
}
