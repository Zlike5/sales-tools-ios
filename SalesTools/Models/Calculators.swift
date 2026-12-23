import Foundation

// MARK: - Parsing & Formatting Helpers

enum NumberFormat {
    /// Parses a user-entered string into a `Double`, stripping commas, dollar signs, percent signs, and whitespace.
    static func parse(_ raw: String) -> Double? {
        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "%", with: "")
        guard !cleaned.isEmpty, let value = Double(cleaned), value.isFinite else {
            return nil
        }
        return value
    }

    /// Formats a number up to `maxDecimals` fractional digits (matches JS `fm(v, d)`).
    static func decimal(_ value: Double?, maxDecimals: Int = 2) -> String {
        guard let value, value.isFinite else { return "—" }
        let normalized = value == 0 ? 0.0 : value
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maxDecimals
        formatter.locale = .current
        return formatter.string(from: NSNumber(value: normalized)) ?? "—"
    }

    /// Formats a number as USD currency (matches JS `money(v)`).
    static func currency(_ value: Double?) -> String {
        guard let value, value.isFinite else { return "—" }
        let normalized = value == 0 ? 0.0 : value
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSNumber(value: normalized)) ?? "—"
    }
}

// MARK: - Tab 1: Increase / Decrease Calculator

enum PercentChangeDirection: Equatable {
    case empty
    case undefined
    case increase
    case decrease
    case flat
}

struct PercentChangeResult: Equatable {
    let text: String
    let direction: PercentChangeDirection
    let percentage: Double?
}

enum PercentChangeCalculator {
    static func calculate(oldValue: Double?, newValue: Double?) -> PercentChangeResult {
        guard let old = oldValue, let new = newValue else {
            return PercentChangeResult(text: "—", direction: .empty, percentage: nil)
        }
        if old == 0 {
            return PercentChangeResult(text: "Undefined", direction: .undefined, percentage: nil)
        }
        let pct = (new - old) / old * 100.0
        if pct > 0 {
            return PercentChangeResult(
                text: "+\(NumberFormat.decimal(pct, maxDecimals: 2))%",
                direction: .increase,
                percentage: pct
            )
        } else if pct < 0 {
            return PercentChangeResult(
                text: "\(NumberFormat.decimal(pct, maxDecimals: 2))%",
                direction: .decrease,
                percentage: pct
            )
        } else {
            return PercentChangeResult(text: "0%", direction: .flat, percentage: 0)
        }
    }
}

// MARK: - Tab 1: Margin Calculator

struct MarginResult: Equatable {
    let cost: Double?
    let revenue: Double?
    let profit: Double?
    let margin: Double?

    var markupPercent: Double? {
        guard let cost, cost != 0, let profit else { return nil }
        return (profit / cost) * 100.0
    }

    var marginPercent: Double? {
        guard let margin else { return nil }
        return margin * 100.0
    }
}

enum MarginCalculator {
    /// Solves missing margin values using the exact pair precedence from `script.js`.
    /// If `margin` > 1, it is divided by 100 (e.g. `25` is treated as `25%`).
    static func solve(
        cost: Double?,
        revenue: Double?,
        profit: Double?,
        margin: Double?
    ) -> MarginResult {
        var c = cost
        var r = revenue
        var p = profit
        var m = margin

        if let mv = m, mv > 1 {
            m = mv / 100.0
        }

        if let cv = c, let rv = r {
            let pv = rv - cv
            p = pv
            m = rv != 0 ? pv / rv : nil
        } else if let cv = c, let pv = p {
            let rv = cv + pv
            r = rv
            m = rv != 0 ? pv / rv : nil
        } else if let cv = c, let mv = m, mv != 1 {
            let rv = cv / (1.0 - mv)
            r = rv
            p = rv - cv
        } else if let rv = r, let pv = p {
            c = rv - pv
            m = rv != 0 ? pv / rv : nil
        } else if let rv = r, let mv = m {
            let pv = rv * mv
            p = pv
            c = rv - pv
        } else if let pv = p, let mv = m, mv != 0 {
            let rv = pv / mv
            r = rv
            c = rv - pv
        }

        return MarginResult(cost: c, revenue: r, profit: p, margin: m)
    }
}

// MARK: - Tab 1: MM to Inches Converter

enum MMConverter {
    static func toInches(_ mm: Double?) -> Double? {
        guard let mm, mm.isFinite else { return nil }
        return mm / 25.4
    }

    static func formattedInches(_ mm: Double?) -> String {
        guard let inches = toInches(mm) else { return "—" }
        return "\(NumberFormat.decimal(inches, maxDecimals: 4)) in"
    }
}

// MARK: - Tab 2: Weight Calculator

enum WeightUnitSystem: String, CaseIterable, Identifiable {
    case imperial = "Imperial"
    case metric = "Metric"

    var id: String { rawValue }
    var isMetric: Bool { self == .metric }
    var dimensionUnitLabel: String { isMetric ? "Millimeters" : "Inches" }
    var weightUnitSuffix: String { isMetric ? "KGS" : "LBS" }
    var densityDecimals: Int { isMetric ? 9 : 5 }
}

enum MaterialShape: String, CaseIterable, Identifiable {
    case sheetBar = "Sheet/Bar"
    case rod = "Rod"
    case roundTube = "Round Tube"
    case squareTube = "Square Tube"

    var id: String { rawValue }
    var requiresThickness: Bool { self != .rod }

    var widthLabel: String {
        switch self {
        case .sheetBar: return "Width"
        case .rod, .roundTube: return "OD (Outer Diameter)"
        case .squareTube: return "Width / OD"
        }
    }

    var thicknessLabel: String {
        switch self {
        case .sheetBar: return "Thickness"
        case .rod: return "Thickness (Not used for Rod)"
        case .roundTube, .squareTube: return "Wall Thickness"
        }
    }
}

struct WeightResult: Equatable {
    let material: Material
    let unitSystem: WeightUnitSystem
    let densityUsed: Double
    let volume: Double?
    /// Pure calculated weight rounded up to 2 decimal places (`ceil(v * d * 100) / 100`).
    /// Note: The `+3` allowance from the original web app has been removed.
    let weight: Double?

    var formattedWeight: String {
        guard let weight else { return "—" }
        return "\(NumberFormat.decimal(weight, maxDecimals: 2)) \(unitSystem.weightUnitSuffix)"
    }
}

enum WeightCalculator {
    static func calculate(
        material: Material,
        unitSystem: WeightUnitSystem,
        shape: MaterialShape,
        thickness: Double?,
        width: Double?,
        length: Double?
    ) -> WeightResult {
        let densityUsed = unitSystem.isMetric ? material.densityKgMm3 : material.densityLbIn3
        let volume = computeVolume(shape: shape, thickness: thickness, width: width, length: length)

        let weight: Double?
        if let volume, volume.isFinite {
            weight = ceil(volume * densityUsed * 100.0) / 100.0
        } else {
            weight = nil
        }

        return WeightResult(
            material: material,
            unitSystem: unitSystem,
            densityUsed: densityUsed,
            volume: volume,
            weight: weight
        )
    }

    static func computeVolume(
        shape: MaterialShape,
        thickness: Double?,
        width: Double?,
        length: Double?
    ) -> Double? {
        guard let w = width, let l = length else { return nil }

        switch shape {
        case .sheetBar:
            guard let t = thickness else { return nil }
            return t * w * l

        case .rod:
            // Thickness is intentionally not required for Rod.
            return Double.pi * pow(w / 2.0, 2.0) * l

        case .roundTube:
            guard let t = thickness else { return nil }
            let inner = w - 2.0 * t
            guard inner > 0 else { return nil }
            return Double.pi * (pow(w / 2.0, 2.0) - pow(inner / 2.0, 2.0)) * l

        case .squareTube:
            guard let t = thickness else { return nil }
            let inner = w - 2.0 * t
            guard inner > 0 else { return nil }
            return (w * w - inner * inner) * l
        }
    }
}

// MARK: - Tab 3: SQFT Calculator

struct SQFTLineInput: Identifiable, Equatable {
    let id: UUID
    var lengthText: String = ""
    var widthText: String = ""
    var quantityText: String = ""

    init(id: UUID = UUID(), lengthText: String = "", widthText: String = "", quantityText: String = "") {
        self.id = id
        self.lengthText = lengthText
        self.widthText = widthText
        self.quantityText = quantityText
    }
}

struct SQFTLineResult: Equatable {
    let id: UUID
    let sqftPerPiece: Int
    let lineSqft: Int
    let lineTotal: Double
    let pricePerSqft: Double
    let quotePerPiece: Double
}

struct SQFTQuoteResult: Equatable {
    let totalSheets: Double
    let sheetPrice: Double
    let totalSqft: Int
    let totalPieces: Double
    let pricePerSqft: Double
    let grandTotal: Double
    let lines: [SQFTLineResult]
}

enum SQFTCalculator {
    static func calculate(
        sheets: Double?,
        sheetPrice: Double?,
        rows: [SQFTLineInput]
    ) -> SQFTQuoteResult {
        let totalSheets = sheets ?? 0
        let unitSheetPrice = sheetPrice ?? 0

        struct Partial {
            let id: UUID
            let sqftPerPiece: Int
            let lineSqft: Int
        }

        var partials: [Partial] = []
        var totalSqft = 0
        var totalPieces = 0.0

        for row in rows {
            let l = NumberFormat.parse(row.lengthText)
            let w = NumberFormat.parse(row.widthText)
            let q = NumberFormat.parse(row.quantityText) ?? 0

            let sqftPerPiece: Int
            if let l, let w {
                sqftPerPiece = Int(ceil(l * w / 144.0))
            } else {
                sqftPerPiece = 0
            }

            let lineSqft = Int(Double(sqftPerPiece) * q)
            totalSqft += lineSqft
            totalPieces += q
            partials.append(Partial(id: row.id, sqftPerPiece: sqftPerPiece, lineSqft: lineSqft))
        }

        let grandTotal = totalSheets * unitSheetPrice
        let pricePerSqft = totalSqft > 0 ? grandTotal / Double(totalSqft) : 0

        let lines = partials.map { partial in
            SQFTLineResult(
                id: partial.id,
                sqftPerPiece: partial.sqftPerPiece,
                lineSqft: partial.lineSqft,
                lineTotal: Double(partial.lineSqft) * pricePerSqft,
                pricePerSqft: pricePerSqft,
                quotePerPiece: Double(partial.sqftPerPiece) * pricePerSqft
            )
        }

        return SQFTQuoteResult(
            totalSheets: totalSheets,
            sheetPrice: unitSheetPrice,
            totalSqft: totalSqft,
            totalPieces: totalPieces,
            pricePerSqft: pricePerSqft,
            grandTotal: grandTotal,
            lines: lines
        )
    }
}
