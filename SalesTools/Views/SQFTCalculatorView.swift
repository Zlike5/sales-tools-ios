import SwiftUI

struct SQFTCalculatorView: View {
    @State private var sheetsText = ""
    @State private var sheetPriceText = ""
    @State private var rows: [SQFTLineInput] = SQFTCalculatorView.defaultRows()

    private static func defaultRows() -> [SQFTLineInput] {
        (0..<5).map { _ in SQFTLineInput() }
    }

    private var quote: SQFTQuoteResult {
        SQFTCalculator.calculate(
            sheets: NumberFormat.parse(sheetsText),
            sheetPrice: NumberFormat.parse(sheetPriceText),
            rows: rows
        )
    }

    var body: some View {
        let q = quote

        ScrollView {
            VStack(spacing: 16) {
                // Header / Top Inputs Card
                ToolCard(
                    title: "SQFT Calculator",
                    subtitle: "Enter Length, Width, and Quantity for each line. SQFT per Piece is always rounded up to the next whole square foot; all quote and total calculations use that rounded value."
                ) {
                    LazyVGrid(
                        columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                        spacing: 12
                    ) {
                        NumericInputField(
                            label: "Total Sheets",
                            placeholder: "0",
                            text: $sheetsText,
                            keyboardType: .numberPad
                        )
                        NumericInputField(
                            label: "Sheet Price $",
                            hint: "Include margin — enter selling price, not sheet cost.",
                            placeholder: "0.00",
                            text: $sheetPriceText
                        )
                    }
                }

                // Dynamic Line Item Cards
                ForEach(Array(rows.indices), id: \.self) { index in
                    if index < q.lines.count {
                        lineItemCard(index: index, lineResult: q.lines[index])
                    }
                }

                // Action Buttons
                HStack(spacing: 12) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            rows.append(SQFTLineInput())
                        }
                    } label: {
                        Label("Add Row", systemImage: "plus")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(AppTheme.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    ClearButton("Clear SQFT Calculator") {
                        sheetsText = ""
                        sheetPriceText = ""
                        rows = Self.defaultRows()
                    }
                }

                // Summary Card
                ToolCard(title: "Summary") {
                    ResultsBox {
                        ResultRow(
                            label: "Total Sheets",
                            value: q.totalSheets > 0 ? NumberFormat.decimal(q.totalSheets, maxDecimals: 0) : "—"
                        )
                        ResultRow(
                            label: "Sheet Price",
                            value: q.sheetPrice > 0 ? NumberFormat.currency(q.sheetPrice) : "—"
                        )
                        ResultRow(
                            label: "Total SQFT",
                            value: NumberFormat.decimal(Double(q.totalSqft), maxDecimals: 0)
                        )
                        ResultRow(
                            label: "Total Pieces",
                            value: NumberFormat.decimal(q.totalPieces, maxDecimals: 0)
                        )
                        ResultRow(
                            label: "SQFT Price",
                            value: q.totalSqft > 0 ? NumberFormat.currency(q.pricePerSqft) : "—"
                        )
                        Divider()
                        ResultRow(
                            label: "Grand Total",
                            value: NumberFormat.currency(q.grandTotal),
                            valueColor: AppTheme.navy,
                            isEmphasized: true
                        )
                    }
                }
            }
            .padding(16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("SQFT Calculator")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func lineItemCard(index: Int, lineResult: SQFTLineResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Line \(index + 1)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.navy)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        rows.remove(at: index)
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.decrease)
                        .padding(7)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(AppTheme.destructiveBorder, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove line \(index + 1)")
            }

            HStack(spacing: 10) {
                NumericInputField(
                    label: "Length (in)",
                    placeholder: "0",
                    text: $rows[index].lengthText
                )
                NumericInputField(
                    label: "Width (in)",
                    placeholder: "0",
                    text: $rows[index].widthText
                )
                NumericInputField(
                    label: "Quantity",
                    placeholder: "0",
                    text: $rows[index].quantityText,
                    keyboardType: .numberPad
                )
            }

            // Computed readouts inside mobile card
            let hasSqft = lineResult.sqftPerPiece > 0
            let hasLine = lineResult.lineSqft > 0
            let hasPrice = lineResult.pricePerSqft > 0

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ],
                spacing: 8
            ) {
                metricBadge(
                    label: "SQFT / Piece",
                    value: hasSqft ? NumberFormat.decimal(Double(lineResult.sqftPerPiece), maxDecimals: 0) : "—"
                )
                metricBadge(
                    label: "Line SQFT",
                    value: hasLine ? NumberFormat.decimal(Double(lineResult.lineSqft), maxDecimals: 0) : "—"
                )
                metricBadge(
                    label: "Line Total",
                    value: hasLine && hasPrice ? NumberFormat.currency(lineResult.lineTotal) : "—",
                    highlight: true
                )
                metricBadge(
                    label: "SQFT Price",
                    value: hasPrice ? NumberFormat.currency(lineResult.pricePerSqft) : "—"
                )
                metricBadge(
                    label: "Quote / Piece",
                    value: hasSqft && hasPrice ? NumberFormat.currency(lineResult.quotePerPiece) : "—"
                )
            }
            .padding(10)
            .background(AppTheme.resultBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
        .padding(14)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 1)
    }

    private func metricBadge(label: String, value: String, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
                .lineLimit(1)
            Text(value)
                .font(.caption.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(highlight ? AppTheme.primary : AppTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack {
        SQFTCalculatorView()
    }
}
