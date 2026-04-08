//
//  HomeView.swift
//  ExpenseTracker
//
//  Created by Arthur on 03.02.2026.
//

import SwiftUI

struct HomeView: View {

    @ObservedObject var viewModel: ExpenseViewModel
    @EnvironmentObject var settings: UserSettings
    @State private var animateBonus = false

    private var remaining: Double {
        viewModel.remainingAmount
    }

    private var summaryExpenses: [Expense] {
        viewModel.currentMonthExpenses
    }

    private var categoryTotals: [(ExpenseCategory, Double)] {
        let grouped = Dictionary(grouping: summaryExpenses, by: { $0.category })
            .mapValues { expenses in
                expenses.reduce(0) { $0 + $1.amount }
            }

        return ExpenseCategory.allCases.compactMap { category in
            let amount = grouped[category, default: 0]
            return amount > 0 ? (category, amount) : nil
        }
    }

    private var totalForChart: Double {
        categoryTotals.reduce(0) { $0 + $1.1 }
    }

    private var spentRatio: Double {
        settings.monthlyLimit > 0
        ? viewModel.totalAmount / settings.monthlyLimit
        : 0
    }

    private var bonusBadgeText: String {
        let value = viewModel.bonusAmount
        let intValue = Int((value).rounded())
        return "+\(intValue)"
    }

    private var glowWidth: CGFloat {
        let base: CGFloat = 72
        let perChar: CGFloat = 9.0
        let minWidth: CGFloat = 72
        let maxWidth: CGFloat = 160
        let computed = base + CGFloat(bonusBadgeText.count) * perChar
        return min(max(computed, minWidth), maxWidth)
    }

    private var glowHeight: CGFloat {
        44
    }

    var body: some View {
        ScrollView {
            ZStack(alignment: .topLeading) {
                VStack(spacing: 20) {

                    Text("Summary")
                        .font(.largeTitle.bold())

                    card {
                        VStack(spacing: 8) {
                            Text("Spent")
                                .foregroundColor(.secondary)

                            Text("\(settings.currency) \(viewModel.totalAmount, specifier: "%.2f")")
                                .font(.title.bold())
                        }
                    }

                    card {
                        VStack(spacing: 12) {

                            HStack {
                                Text("Monthly limit")
                                Spacer()
                                Text("\(Int(spentRatio * 100))%")
                                    .foregroundColor(spentRatio > 1 ? .red : .secondary)
                            }
                            .font(.subheadline)

                            ProgressView(value: min(spentRatio, 1))
                                .tint(spentRatio > 1 ? .red : .green)
                                .scaleEffect(x: 1, y: 2)

                            if spentRatio > 1 {
                                Text("⚠️ Limit exceeded")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                    }

                    HStack {
                        card {
                            VStack {
                                Text("Remaining")
                                    .foregroundColor(.secondary)
                                Text("\(settings.currency) \(remaining, specifier: "%.0f")")
                                    .font(.headline)
                                    .foregroundColor(remaining < 0 ? .red : .green)
                            }
                        }

                        card {
                            VStack {
                                Text("Expenses")
                                    .foregroundColor(.secondary)
                                Text("\(viewModel.expensesCount)")
                                    .font(.headline)
                            }
                        }
                    }

                    card {
                        VStack(spacing: 14) {
                            Text("Total expenses")
                                .foregroundColor(.secondary)

                            Text("\(settings.currency) \(totalForChart, specifier: "%.2f")")
                                .font(.title.bold())

                            if categoryTotals.isEmpty {
                                Text("No expenses yet")
                                    .foregroundColor(.secondary)
                                    .padding(.vertical, 20)
                            } else {
                                PieChartView(slices: makeSlices(from: categoryTotals))
                                    .frame(maxWidth: 260)
                            }
                        }
                    }

                    card {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Breakdown")
                                .font(.headline)

                            if categoryTotals.isEmpty {
                                Text("Add expenses to see a category breakdown.")
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(categoryTotals, id: \.0) { category, amount in
                                    HStack {
                                        ZStack {
                                            Circle()
                                                .fill(color(for: category).opacity(0.18))
                                                .frame(width: 32, height: 32)
                                            Image(systemName: category.systemImage)
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(color(for: category))
                                        }

                                        Text(category.rawValue)

                                        Spacer()

                                        Text("\(settings.currency) \(amount, specifier: "%.2f")")
                                            .font(.subheadline.weight(.semibold))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()

                if viewModel.bonusAmount > 0 {
                    bonusBadge
                        .padding(.top, 10)
                        .padding(.leading, 10)
                }
            }
        }
        .onAppear {
            if viewModel.bonusAmount > 0 {
                startBonusPulse()
            }
        }
        .onChange(of: viewModel.bonusAmount) { newValue in
            if newValue > 0 {
                rewardPop()
                startBonusPulse()
            } else {
                animateBonus = false
            }
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Bonus badge (top-left)

    private var bonusBadge: some View {
        ZStack {
            Capsule()
                .fill(Color.green.opacity(0.24))
                .frame(width: glowWidth, height: glowHeight)
                .scaleEffect(x: animateBonus ? 1.12 : 0.95,
                             y: animateBonus ? 1.05 : 0.95,
                             anchor: .center)
                .blur(radius: animateBonus ? 12 : 8)
                .animation(
                    .easeInOut(duration: 1.2)
                        .repeatForever(autoreverses: true),
                    value: animateBonus
                )
                .transition(.opacity.combined(with: .scale))

            Image(systemName: "gift.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.green)
                .padding(10)
                .background(
                    Circle()
                        .fill(Color(uiColor: .systemBackground))
                        .shadow(color: .black.opacity(0.08), radius: 5, x: 0, y: 2)
                )
                .scaleEffect(animateBonus ? 1.0 : 0.6)
                .opacity(animateBonus ? 1.0 : 0.0)
                .animation(
                    .spring(response: 0.45, dampingFraction: 0.65, blendDuration: 0.2),
                    value: animateBonus
                )
                .accessibilityLabel("Bonus")
                .accessibilityValue("+\(viewModel.bonusAmount, specifier: "%.2f")")
                .overlay(
                    Text(bonusBadgeText)
                        .font(.system(size: 12, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(Color.green)
                        )
                        .offset(x: glowWidth/2 - 6, y: -22)
                        .opacity(animateBonus ? 1.0 : 0.0)
                        .scaleEffect(animateBonus ? 1.0 : 0.7)
                        .animation(
                            .spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0.2),
                            value: animateBonus
                        )
                )
        }
        .contentShape(Rectangle())
    }

    // MARK: - Animations

    private func rewardPop() {
        animateBonus = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            animateBonus = true
        }
    }

    private func startBonusPulse() {
        guard viewModel.bonusAmount > 0 else { return }
        if !animateBonus {
            animateBonus = true
        }
    }

    private func color(for category: ExpenseCategory) -> Color {
        switch category {
        case .food:
            return .orange
        case .transport:
            return .blue
        case .entertainment:
            return .pink
        case .utilities:
            return .green
        case .other:
            return .purple
        }
    }

    private func makeSlices(from totals: [(ExpenseCategory, Double)]) -> [PieSlice] {
        let total = totals.reduce(0) { $0 + $1.1 }
        guard total > 0 else { return [] }

        var start = Angle.degrees(-90)
        return totals.map { category, amount in
            let angle = Angle.degrees((amount / total) * 360)
            let percentage = amount / total
            defer { start += angle }
            return PieSlice(
                startAngle: start,
                endAngle: start + angle,
                color: color(for: category),
                percentage: percentage
            )
        }
    }
}

private struct PieSlice: Identifiable {
    let id = UUID()
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
    let percentage: Double
}

private struct PieChartView: View {
    let slices: [PieSlice]

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = size / 2

            ZStack {
                ForEach(slices) { slice in
                    Path { path in
                        path.move(to: center)
                        path.addArc(
                            center: center,
                            radius: radius,
                            startAngle: slice.startAngle,
                            endAngle: slice.endAngle,
                            clockwise: false
                        )
                    }
                    .fill(slice.color)

                    if slice.percentage >= 0.06 {
                        let midAngle = Angle.degrees((slice.startAngle.degrees + slice.endAngle.degrees) / 2)
                        let labelRadius = radius * 0.62
                        let x = center.x + CGFloat(cos(midAngle.radians)) * labelRadius
                        let y = center.y + CGFloat(sin(midAngle.radians)) * labelRadius

                        Text("\(Int((slice.percentage * 100).rounded()))%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .position(x: x, y: y)
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

#Preview {
    HomeView(viewModel: ExpenseViewModel())
        .environmentObject(UserSettings())
}
