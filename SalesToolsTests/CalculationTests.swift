import XCTest
@testable import SalesTools

final class CalculationTests: XCTestCase {
    // MARK: - Increase / Decrease Tests

    func testPercentChangeIncrease() {
        let res = PercentChangeCalculator.calculate(oldValue: 100, newValue: 125)
        XCTAssertEqual(res.direction, .increase)
        XCTAssertEqual(res.text, "+25%")
    }

    func testPercentChangeDecrease() {
        let res = PercentChangeCalculator.calculate(oldValue: 200, newValue: 150)
        XCTAssertEqual(res.direction, .decrease)
        XCTAssertEqual(res.text, "-25%")
    }

    func testPercentChangeOldZeroIsUndefined() {
        let res = PercentChangeCalculator.calculate(oldValue: 0, newValue: 50)
        XCTAssertEqual(res.direction, .undefined)
        XCTAssertEqual(res.text, "Undefined")
    }

    func testPercentChangeMissingInput() {
        let res = PercentChangeCalculator.calculate(oldValue: 100, newValue: nil)
        XCTAssertEqual(res.direction, .empty)
        XCTAssertEqual(res.text, "—")
    }

    // MARK: - Margin Solver Tests (All 6 Input Pairs)

    func testMarginCostAndRevenue() {
        let res = MarginCalculator.solve(cost: 75, revenue: 100, profit: nil, margin: nil)
        XCTAssertEqual(res.profit ?? 0, 25, accuracy: 0.0001)
        XCTAssertEqual(res.margin ?? 0, 0.25, accuracy: 0.0001)
        XCTAssertEqual(res.markupPercent ?? 0, 33.3333, accuracy: 0.01)
    }

    func testMarginCostAndProfit() {
        let res = MarginCalculator.solve(cost: 75, revenue: nil, profit: 25, margin: nil)
        XCTAssertEqual(res.revenue ?? 0, 100, accuracy: 0.0001)
        XCTAssertEqual(res.margin ?? 0, 0.25, accuracy: 0.0001)
    }

    func testMarginCostAndMarginWholePercent() {
        // Whole number > 1 should divide by 100 (25 -> 0.25)
        let res = MarginCalculator.solve(cost: 75, revenue: nil, profit: nil, margin: 25)
        XCTAssertEqual(res.revenue ?? 0, 100, accuracy: 0.0001)
        XCTAssertEqual(res.profit ?? 0, 25, accuracy: 0.0001)
    }

    func testMarginRevenueAndProfit() {
        let res = MarginCalculator.solve(cost: nil, revenue: 100, profit: 30, margin: nil)
        XCTAssertEqual(res.cost ?? 0, 70, accuracy: 0.0001)
        XCTAssertEqual(res.margin ?? 0, 0.30, accuracy: 0.0001)
    }

    func testMarginRevenueAndMarginDecimal() {
        let res = MarginCalculator.solve(cost: nil, revenue: 200, profit: nil, margin: 0.40)
        XCTAssertEqual(res.profit ?? 0, 80, accuracy: 0.0001)
        XCTAssertEqual(res.cost ?? 0, 120, accuracy: 0.0001)
    }

    func testMarginProfitAndMargin() {
        let res = MarginCalculator.solve(cost: nil, revenue: nil, profit: 50, margin: 25)
        XCTAssertEqual(res.revenue ?? 0, 200, accuracy: 0.0001)
        XCTAssertEqual(res.cost ?? 0, 150, accuracy: 0.0001)
    }

    // MARK: - MM to Inches Tests

    func testMMToInches() {
        XCTAssertEqual(MMConverter.toInches(25.4) ?? 0, 1.0, accuracy: 0.0001)
        XCTAssertEqual(MMConverter.formattedInches(25.4), "1 in")
        XCTAssertEqual(MMConverter.formattedInches(10), "0.3937 in")
        XCTAssertEqual(MMConverter.formattedInches(nil), "—")
    }

    // MARK: - Weight Calculator Tests (NO +3 allowance)

    func testMaterialCatalogCount() {
        XCTAssertEqual(Material.catalog.count, 30)
    }

    func testWeightSheetImperialNoPlusThree() {
        let acrylic = Material.catalog.first { $0.name == "Acrylic PMMA" }!
        let res = WeightCalculator.calculate(
            material: acrylic,
            unitSystem: .imperial,
            shape: .sheetBar,
            thickness: 0.25,
            width: 48,
            length: 96
        )
        // Volume = 0.25 * 48 * 96 = 1152 in³
        // Pure weight = ceil(1152 * 0.04329 * 100) / 100 = ceil(4987.008) / 100 = 49.88 (NO +3!)
        XCTAssertEqual(res.volume ?? 0, 1152, accuracy: 0.0001)
        XCTAssertEqual(res.weight ?? 0, 49.88, accuracy: 0.0001)
        XCTAssertEqual(res.formattedWeight, "49.88 LBS")
    }

    func testWeightRodIgnoresMissingThickness() {
        let hdpe = Material.catalog.first { $0.name == "HDPE" }!
        let res = WeightCalculator.calculate(
            material: hdpe,
            unitSystem: .imperial,
            shape: .rod,
            thickness: nil,
            width: 2.0,
            length: 12.0
        )
        let expectedVol = Double.pi * 1.0 * 12.0
        let expectedWeight = ceil(expectedVol * hdpe.densityLbIn3 * 100.0) / 100.0
        XCTAssertEqual(res.volume ?? 0, expectedVol, accuracy: 0.0001)
        XCTAssertEqual(res.weight ?? 0, expectedWeight, accuracy: 0.0001)
    }

    func testWeightMetricSheetNoPlusThree() {
        let pc = Material.catalog.first { $0.name == "Polycarbonate PC" }!
        let res = WeightCalculator.calculate(
            material: pc,
            unitSystem: .metric,
            shape: .sheetBar,
            thickness: 10,
            width: 1000,
            length: 2000
        )
        // Volume = 20,000,000 mm³, density = 1.2 / 1,000,000 = 0.0000012 kg/mm³
        // Pure weight = 24.0 KGS
        XCTAssertEqual(res.volume ?? 0, 20_000_000, accuracy: 0.1)
        XCTAssertEqual(res.weight ?? 0, 24.0, accuracy: 0.0001)
        XCTAssertEqual(res.formattedWeight, "24 KGS")
    }

    func testWeightTubeInvalidInnerReturnsNil() {
        let abs = Material.catalog.first { $0.name == "ABS" }!
        let round = WeightCalculator.calculate(
            material: abs,
            unitSystem: .imperial,
            shape: .roundTube,
            thickness: 1.0,
            width: 2.0,
            length: 10.0
        )
        XCTAssertNil(round.volume)
        XCTAssertNil(round.weight)

        let square = WeightCalculator.calculate(
            material: abs,
            unitSystem: .imperial,
            shape: .squareTube,
            thickness: 1.5,
            width: 2.0,
            length: 10.0
        )
        XCTAssertNil(square.volume)
        XCTAssertNil(square.weight)
    }

    // MARK: - SQFT Calculator Tests

    func testSQFTRoundsUpPerPiece() {
        let rows = [
            SQFTLineInput(lengthText: "13", widthText: "13", quantityText: "2"), // 169/144 = 1.17 -> ceil 2 sqft/pc -> 4 line sqft
            SQFTLineInput(lengthText: "24", widthText: "24", quantityText: "3")  // 576/144 = 4 sqft/pc -> 12 line sqft
        ]
        let quote = SQFTCalculator.calculate(sheets: 1, sheetPrice: 160, rows: rows)

        XCTAssertEqual(quote.lines[0].sqftPerPiece, 2)
        XCTAssertEqual(quote.lines[0].lineSqft, 4)
        XCTAssertEqual(quote.lines[1].sqftPerPiece, 4)
        XCTAssertEqual(quote.lines[1].lineSqft, 12)
        XCTAssertEqual(quote.totalSqft, 16)
        XCTAssertEqual(quote.totalPieces, 5, accuracy: 0.0001)
        XCTAssertEqual(quote.pricePerSqft, 10.0, accuracy: 0.0001)
        XCTAssertEqual(quote.grandTotal, 160.0, accuracy: 0.0001)
        XCTAssertEqual(quote.lines[0].quotePerPiece, 20.0, accuracy: 0.0001)
        XCTAssertEqual(quote.lines[0].lineTotal, 40.0, accuracy: 0.0001)
    }
}
