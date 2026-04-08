//
//  ExpenseDetailView.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import SwiftUI

struct ExpenseDetailView: View {

    let expense: Expense
    @ObservedObject var viewModel: ExpenseViewModel
    @EnvironmentObject var settings: UserSettings

    @State private var showEdit = false

    var body: some View {
        VStack(spacing: 20) {

            Image(systemName: expense.category.systemImage)
                .font(.system(size: 48))
                .foregroundColor(.blue)
                .padding(.top)

            Text(expense.title)
                .font(.title)
                .fontWeight(.semibold)

            Text("\(settings.currency) \(expense.amount, specifier: "%.2f")")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.blue)

            VStack(spacing: 8) {
                HStack {
                    Text("Category")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(expense.category.rawValue)
                }

                HStack {
                    Text("Date")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(
                        expense.date.formatted(
                            date: .abbreviated,
                            time: .omitted
                        )
                    )
                }
                if let comment = expense.comment, !comment.isEmpty {
                    HStack(alignment: .top) {
                        Text("Comment")
                            .foregroundColor(.secondary)

                        Spacer()

                        Text(comment)
                            .multilineTextAlignment(.trailing)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal)

            Button {
                showEdit.toggle()
            } label: {
                Label("Edit Expense", systemImage: "pencil")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEdit) {
            ExpenseFormView(
                viewModel: viewModel,
                expense: expense
            )
        }
    }
}
#Preview {
    let settings = UserSettings()

    let sampleExpense = Expense(
        id: UUID(),
        title: "Groceries",
        amount: 45.80,
        category: .food,
        date: Date(),
        comment: "Bought fruits, milk and bread"
    )

    ExpenseDetailView(
        expense: sampleExpense,
        viewModel: ExpenseViewModel()
    )
    .environmentObject(settings)
}
