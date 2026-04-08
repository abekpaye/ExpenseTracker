//
//  ExpenseListView.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import SwiftUI

struct ExpenseListView: View {

    @ObservedObject var viewModel: ExpenseViewModel
    @EnvironmentObject var settings: UserSettings

    @State private var showAddExpense = false

    var body: some View {
        ZStack {
            List {
                ForEach(viewModel.displayedExpenses) { expense in
                    NavigationLink {
                        ExpenseDetailView(expense: expense, viewModel: viewModel)
                    } label: {
                        expenseRow(expense)
                    }
                }
                .onDelete(perform: viewModel.deleteExpense)
            }
            .refreshable {
                Task {
                    await viewModel.loadExpensesFromNetwork()
                }
            }

            if viewModel.isLoading {
                ProgressView("Loading...")
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }
        }
        .navigationTitle("Expenses")
        .toolbar {
            Button {
                withAnimation(.spring()) {
                    showAddExpense.toggle()
                }
            } label: {
                Image(systemName: "plus")
            }
        }
        .sheet(isPresented: $showAddExpense) {
            ExpenseFormView(viewModel: viewModel)
                .environmentObject(settings)
        }
        .onAppear {
            Task {
                await viewModel.loadExpensesFromNetwork()
            }
        }
    }

    // MARK: - Row

    @ViewBuilder
    private func expenseRow(_ expense: Expense) -> some View {
        HStack(spacing: 12) {

            Image(systemName: expense.category.systemImage)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(expense.title)
                        .font(.headline)

                    Spacer()

                    Text("\(settings.currency) \(expense.amount, specifier: "%.2f")")
                        .font(.headline)
                        .foregroundColor(.blue)
                }

                HStack {
                    Text(expense.category.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Spacer()

                    Text(
                        expense.date.formatted(
                            date: .abbreviated,
                            time: .omitted
                        )
                    )
                    .font(.caption)
                    .foregroundColor(.gray)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
