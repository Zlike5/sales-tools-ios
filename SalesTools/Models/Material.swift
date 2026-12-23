import Foundation

struct Material: Identifiable, Hashable {
    let id: String
    let name: String
    let densityLbIn3: Double
    let densityGCm3: Double

    /// Metric density converted from g/cm³ to kg/mm³ (`g/cm³ / 1_000_000`).
    var densityKgMm3: Double {
        densityGCm3 / 1_000_000.0
    }

    init(name: String, densityLbIn3: Double, densityGCm3: Double) {
        self.id = name
        self.name = name
        self.densityLbIn3 = densityLbIn3
        self.densityGCm3 = densityGCm3
    }

    /// Exact 30 materials and densities ported from `materials.js`.
    static let catalog: [Material] = [
        Material(name: "Acrylic PMMA", densityLbIn3: 0.04329, densityGCm3: 1.19),
        Material(name: "ABS", densityLbIn3: 0.03806, densityGCm3: 1.05),
        Material(name: "Polycarbonate PC", densityLbIn3: 0.04365, densityGCm3: 1.2),
        Material(name: "PVC Rigid", densityLbIn3: 0.05078, densityGCm3: 1.4),
        Material(name: "PVC CPVC", densityLbIn3: 0.055, densityGCm3: 1.52),
        Material(name: "PVC APVC", densityLbIn3: 0.051, densityGCm3: 1.41),
        Material(name: "Foam PVC", densityLbIn3: 0.025, densityGCm3: 0.70),
        Material(name: "HDPE", densityLbIn3: 0.03445, densityGCm3: 0.95),
        Material(name: "LDPE", densityLbIn3: 0.03264, densityGCm3: 0.9),
        Material(name: "Polypropylene PP", densityLbIn3: 0.03264, densityGCm3: 0.9),
        Material(name: "UHMW Polyethylene", densityLbIn3: 0.03409, densityGCm3: 0.94),
        Material(name: "Acetal Delrin POM", densityLbIn3: 0.05136, densityGCm3: 1.42),
        Material(name: "Nylon PA6", densityLbIn3: 0.04112, densityGCm3: 1.135),
        Material(name: "Nylon PA66", densityLbIn3: 0.04148, densityGCm3: 1.145),
        Material(name: "Polystyrene PS", densityLbIn3: 0.03843, densityGCm3: 1.06),
        Material(name: "High Impact Polystyrene (HIPS)", densityLbIn3: 0.038, densityGCm3: 1.06),
        Material(name: "PETG", densityLbIn3: 0.04688, densityGCm3: 1.29),
        Material(name: "PPO / PPE", densityLbIn3: 0.039, densityGCm3: 1.10),
        Material(name: "PEEK", densityLbIn3: 0.048, densityGCm3: 1.32),
        Material(name: "ULTEM / PEI", densityLbIn3: 0.046, densityGCm3: 1.28),
        Material(name: "Polysulfone PSU", densityLbIn3: 0.0458, densityGCm3: 1.264),
        Material(name: "PTFE Teflon", densityLbIn3: 0.07834, densityGCm3: 2.16),
        Material(name: "TPU Shore 95A", densityLbIn3: 0.04329, densityGCm3: 1.19),
        Material(name: "Polyurethane PU", densityLbIn3: 0.04329, densityGCm3: 1.19),
        Material(name: "Urethane", densityLbIn3: 0.043, densityGCm3: 1.19),
        Material(name: "Phenolic", densityLbIn3: 0.05, densityGCm3: 1.40),
        Material(name: "Acetate", densityLbIn3: 0.047, densityGCm3: 1.31),
        Material(name: "Calendared Vinyl", densityLbIn3: 0.051, densityGCm3: 1.4),
        Material(name: "Mylar Film", densityLbIn3: 0.05, densityGCm3: 1.38),
        Material(name: "ACM", densityLbIn3: 0.05, densityGCm3: 1.40),
    ]
}
