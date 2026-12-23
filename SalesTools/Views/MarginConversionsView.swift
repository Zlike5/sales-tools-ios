import SwiftUI

struct MarginConversionsView: View {
    // Increase / Decrease (3 rows)
    @State private var chgOld: [String] = ["", "", ""]
    @State private var chgNew: [String] = ["", "", ""]

    // Margin Calculator
    @State private var costText = ""
    @State private var revText = ""
    @State private var profitText = ""
    @State private var marginText = ""

    // MM to Inches Converter (6 rows)
    @State private var mmInputs: [String] = Array(repeating: "", count: 6)

    private var marginResult: MarginResult {
        MarginCalculator.solve(
            cost: NumberFormat.parse(costText),
            revenue: NumberFormat.parse(revText),
            profit: NumberFormat.parse(profitText),
            margin: NumberFormat.parse(marginText)
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                increaseDecreaseCard
                marginCard
                mmConverterCard
            }
            .padding(16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Sales Tools")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Increase / Decrease Card

    private var increaseDecreaseCard: some View {
        ToolCard(
            title: "Increase / Decrease",
            subtitle: "Percentage change: (new − old) ÷ old.",
            trailing: {
                ClearButton("Clear") {
                    chgOld = ["", "", ""]
                    chgNew = ["", "", ""]
                }
            }
        ) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("#")
                        .frame(width: 18, alignment: .leading)
                    Text("Old Value")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("New Value")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Change")
                        .frame(width: 82, alignment: .trailing)
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.textSecondary)
                .padding(.horizontal, 4)

                ForEach(0..<3, id: \.self) { idx in
                    let result = PercentChangeCalculator.calculate(
                        oldValue: NumberFormat.parse(chgOld[idx]),
                        newValue: NumberFormat.parse(chgNew[idx])
                    )

                    HStack(spacing: 8) {
                        Text("\(idx + 1)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                            .frame(width: 18, alignment: .leading)

                        CompactNumericField(placeholder: "Old", text: $chgOld[idx])
                        CompactNumericField(placeholder: "New", text: $chgNew[idx])

                        Text(result.text)
                            .font(.subheadline.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(color(for: result.direction))
                            .frame(width: 82, alignment: .trailing)
                            .minimumScaleFactor(0.75)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 2)
                }

                Text("An old value of 0 has no defined percentage change.")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 2)
            }
        }
    }

    private func color(for direction: PercentChangeDirection) -> Color {
        switch direction {
        case .increase: return AppTheme.increase
        case .decrease: return AppTheme.decrease
        case .undefined, .flat, .empty: return AppTheme.textPrimary
        }
    }

    // MARK: - Margin Card

    private var marginCard: some View {
        ToolCard(
            title: "Margin Calculator",
            subtitle: "Enter any two values to calculate the rest."
        ) {
            VStack(spacing: 12) {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                    spacing: 12
                ) {
                    NumericInputField(label: "Cost (COGS) $", placeholder: "0.00", text: $costText)
                    NumericInputField(label: "Revenue (Price) $", placeholder: "0.00", text: $revText)
                    NumericInputField(label: "Profit $", placeholder: "0.00", text: $profitText)
                    NumericInputField(label: "Margin %", placeholder: "e.g. 25", text: $marginText)
                }

                HStack {
                    Spacer()
                    ClearButton("Clear Margin Fields") {
                        costText = ""
                        revText = ""
                        profitText = ""
                        marginText = ""
                    }
                }

                let res = marginResult
                ResultsBox {
                    ResultRow(label: "Cost:", value: NumberFormat.currency(res.cost))
                    ResultRow(label: "Revenue:", value: NumberFormat.currency(res.revenue))
                    ResultRow(label: "Profit:", value: NumberFormat.currency(res.profit))
                    ResultRow(
                        label: "Margin:",
                        value: res.marginPercent.map { "\(NumberFormat.decimal($0, maxDecimals: 2))%" } ?? "—"
                    )
                    ResultRow(
                        label: "Markup:",
                        value: res.markupPercent.map { "\(NumberFormat.decimal($0, maxDecimals: 2))%" } ?? "—"
                    )
                }
            }
        }
    }

    // MARK: - MM to Inches Card

    private var mmConverterCard: some View {
        ToolCard(
            title: "MM to Inches Converter",
            subtitle: "Convert up to six values at once."
        ) {
            VStack(spacing: 8) {
                HStack {
                    Text("Millimeters (mm)")
                    Spacer()
                    Text("Inches (in)")
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.textSecondary)
                .padding(.horizontal, 4)

                ForEach(0..<6, id: \.self) { idx in
                    HStack(spacing: 12) {
                        CompactNumericField(placeholder: "mm", text: $mmInputs[idx])
                        Text(MMConverter.formattedInches(NumberFormat.parse(mmInputs[idx])))
                            .font(.subheadline.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(AppTheme.primary)
                            .frame(minWidth: 100, alignment: .trailing)
                    }
                }

                HStack {
                    Spacer()
                    ClearButton("Clear Conversions") {
                        mmInputs = Array(repeating: "", count: 6)
                    }
                }
                .padding(.top, 4)
            }
        }
    }
}

#Preview {
    NavigationStack {
        MarginConversionsView()
    }
}
