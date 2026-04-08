//
//  ExpenseFormView.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import SwiftUI

struct ExpenseFormView: View {
    
    @ObservedObject var viewModel: ExpenseViewModel
    var expense: Expense?
    
    @EnvironmentObject var settings: UserSettings
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var amount: String = ""
    @State private var category: ExpenseCategory = .food
    @State private var date = Date()
    @State private var comment: String = ""
    
    private var isFormValid: Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return false }
        guard let value = Double(amount), value > 0 else { return false }
        return true
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                Section(header: Text("Expense Info")) {
                    TextField("Title", text: $title)
                    
                    TextField("Amount (\(settings.currency))", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    Picker("Category", selection: $category) {
                        ForEach(ExpenseCategory.allCases, id: \.self) { category in
                            Text(category.rawValue)
                        }
                    }
                    
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                Section(header: Text("Comment")) {
                    TextEditor(text: $comment)
                        .frame(height: 80)
                        .scrollContentBackground(.hidden)
                        .background(Color(uiColor: .tertiarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                
                Button("Save") {
                    guard let amountValue = Double(amount), amountValue > 0 else { return }
                    
                    let newExpense = Expense(
                        id: expense?.id ?? UUID(),
                        title: title,
                        amount: amountValue,
                        category: category,
                        date: date,
                        comment: comment.isEmpty ? nil : comment
                    )
                    
                    if expense == nil {
                        viewModel.addExpense(newExpense)
                    } else {
                        viewModel.updateExpense(newExpense)
                    }
                    
                    dismiss()
                }
                .disabled(!isFormValid)
            }
            .navigationTitle("Expense")
            .onAppear {
                if let expense = expense {
                    title = expense.title
                    amount = String(expense.amount)
                    category = expense.category
                    date = expense.date
                    comment = expense.comment ?? ""
                }
            }
        }
    }
}
    
#Preview {
    let settings = UserSettings()
    let viewModel = ExpenseViewModel()

    ExpenseFormView(viewModel: viewModel)
        .environmentObject(settings)
}
