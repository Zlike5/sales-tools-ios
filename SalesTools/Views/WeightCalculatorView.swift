import SwiftUI

struct WeightCalculatorView: View {
    @State private var unitSystem: WeightUnitSystem = .imperial
    @State private var shape: MaterialShape = .sheetBar
    @State private var selectedMaterial: Material = Material.catalog[0]
    @State private var thicknessText = ""
    @State private var widthText = ""
    @State private var lengthText = ""

    private var result: WeightResult {
        WeightCalculator.calculate(
            material: selectedMaterial,
            unitSystem: unitSystem,
            shape: shape,
            thickness: NumberFormat.parse(thicknessText),
            width: NumberFormat.parse(widthText),
            length: NumberFormat.parse(lengthText)
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ToolCard(title: "Weight Calculator") {
                    VStack(alignment: .leading, spacing: 14) {
                        // Units segmented picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Units")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            Picker("Units", selection: $unitSystem) {
                                ForEach(WeightUnitSystem.allCases) { unit in
                                    Text(unit == .imperial ? "Imperial (in / LBS)" : "Metric (mm / KGS)")
                                        .tag(unit)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        // Shape picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Shape")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            Menu {
                                ForEach(MaterialShape.allCases) { item in
                                    Button(item.rawValue) {
                                        shape = item
                                    }
                                }
                            } label: {
                                pickerLabel(text: shape.rawValue)
                            }
                        }

                        // Material picker (all 30 materials)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Material")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            Menu {
                                ForEach(Material.catalog) { mat in
                                    Button(mat.name) {
                                        selectedMaterial = mat
                                    }
                                }
                            } label: {
                                pickerLabel(text: selectedMaterial.name)
                            }
                        }

                        // Dimension inputs
                        let unitSuffix = unitSystem.dimensionUnitLabel
                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                            spacing: 12
                        ) {
                            NumericInputField(
                                label: "\(shape.thicknessLabel) - \(unitSuffix)",
                                placeholder: shape.requiresThickness ? "0" : "—",
                                text: $thicknessText,
                                isDisabled: !shape.requiresThickness
                            )
                            NumericInputField(
                                label: "\(shape.widthLabel) - \(unitSuffix)",
                                placeholder: "0",
                                text: $widthText
                            )
                        }

                        NumericInputField(
                            label: "Length - \(unitSuffix)",
                            placeholder: "0",
                            text: $lengthText
                        )

                        HStack {
                            Spacer()
                            ClearButton("Clear Fields") {
                                thicknessText = ""
                                widthText = ""
                                lengthText = ""
                            }
                        }

                        // Results box
                        let res = result
                        ResultsBox {
                            ResultRow(
                                label: "Total Weight:",
                                value: res.formattedWeight,
                                valueColor: AppTheme.navy,
                                isEmphasized: true
                            )
                            Divider()
                            ResultRow(
                                label: "Density (lb/in³):",
                                value: NumberFormat.decimal(selectedMaterial.densityLbIn3, maxDecimals: 5)
                            )
                            ResultRow(
                                label: "Density (kg/mm³):",
                                value: NumberFormat.decimal(selectedMaterial.densityKgMm3, maxDecimals: 9)
                            )
                            ResultRow(
                                label: "Density Used:",
                                value: NumberFormat.decimal(res.densityUsed, maxDecimals: unitSystem.densityDecimals)
                            )
                            ResultRow(
                                label: "Volume:",
                                value: NumberFormat.decimal(res.volume, maxDecimals: 4)
                            )
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Weight Calculator")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func pickerLabel(text: String) -> some View {
        HStack {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(1)
            Spacer()
            Image(systemName: "chevron.up.chevron.down")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .stroke(AppTheme.inputBorder, lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack {
        WeightCalculatorView()
    }
}
