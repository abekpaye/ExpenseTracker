//
//  ExpenseViewModel.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import Combine
import Foundation
import SwiftUI

final class ExpenseViewModel: ObservableObject {

    @Published var expenses: [Expense] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let firestore = FirestoreService.shared
    private var didSeedFromNetwork = false

    var settings: UserSettings?

    var totalAmount: Double {
        currentMonthExpenses.reduce(0) { $0 + $1.amount }
    }

    var expensesCount: Int {
        expenses.count
    }

    var currentMonthExpenses: [Expense] {
        let calendar = Calendar.current
        let now = Date()

        return expenses.filter {
            calendar.isDate($0.date, equalTo: now, toGranularity: .month)
        }
    }

    func attachSettings(_ settings: UserSettings) {
        self.settings = settings
    }

    // MARK: - CRUD

    func addExpense(_ expense: Expense) {
        expenses.append(expense)
        Task { [weak self] in
            do {
                try await self?.firestore.add(expense)
            } catch {
                await MainActor.run {
                    self?.errorMessage = "Failed to save expense"
                }
            }
        }
    }

    func deleteExpense(at offsets: IndexSet) {
        let idsToDelete = offsets.map { expenses[$0].id }
        expenses.remove(atOffsets: offsets)

        Task { [weak self] in
            do {
                for id in idsToDelete {
                    try await self?.firestore.delete(id: id)
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = "Failed to delete expense"
                }
            }
        }
    }

    func updateExpense(_ expense: Expense) {
        guard let index = expenses.firstIndex(where: { $0.id == expense.id }) else {
            errorMessage = "Failed to update expense"
            return
        }

        expenses[index] = expense

        Task { [weak self] in
            do {
                try await self?.firestore.update(expense)
            } catch {
                await MainActor.run {
                    self?.errorMessage = "Failed to update expense"
                }
            }
        }
    }

    // MARK: - Limits & Bonuses

    var remainingAmount: Double {
        guard let settings else { return 0 }
        return settings.monthlyLimit - totalAmount + bonusAmount
    }

    var isLimitExceeded: Bool {
        remainingAmount < 0
    }

    // MARK: - Sorting & Filtering

    enum SortOption: String, CaseIterable {
        case date = "Date"
        case amount = "Amount"
    }

    @Published var selectedSort: SortOption = .date
    @Published var selectedCategory: ExpenseCategory? = nil

    func sortExpenses(_ expenses: [Expense]) -> [Expense] {
        switch selectedSort {
        case .date:
            return expenses.sorted { $0.date > $1.date }
        case .amount:
            return expenses.sorted { $0.amount > $1.amount }
        }
    }

    func filterExpenses(_ expenses: [Expense]) -> [Expense] {
        guard let category = selectedCategory else {
            return expenses
        }
        return expenses.filter { $0.category == category }
    }

    var displayedExpenses: [Expense] {
        let filtered = filterExpenses(expenses)
        return sortExpenses(filtered)
    }

    // MARK: - Loading

    @MainActor
    func loadExpensesFromStorage() {
        firestore.observeAll { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                switch result {
                case .success(let stored):
                    self.expenses = stored.sorted { $0.date > $1.date }
                    self.errorMessage = nil
                case .failure:
                    self.errorMessage = "Failed to load saved expenses"
                }
            }
        }
    }

    @MainActor
    func loadExpensesFromNetwork() async {
        //guard expenses.isEmpty, !didSeedFromNetwork else { return }

        isLoading = true
        errorMessage = nil

        do {
            let remoteExpenses = try await NetworkService.shared.fetchRemoteExpenses()
            expenses = remoteExpenses
            didSeedFromNetwork = true

            Task { [weak self] in
                for expense in remoteExpenses {
                    try? await self?.firestore.add(expense)
                }
            }
            isLoading = false
        } catch {
            errorMessage = "Failed to load data"
            isLoading = false
        }
    }

    // MARK: - Bonuses Logic

    var exceededAmount: Double {
        guard let settings else { return 0 }
        return max(0, totalAmount - settings.monthlyLimit)
    }

    var bonusAmount: Double {
        exceededAmount * 0.1
    }
}
