# Sales Tools (iOS / SwiftUI)

Native SwiftUI port of the **Sales Tools** web app targeting **iOS 17.0+** and **Swift 5.9+**.

## Key Changes from the Web App
- **Weight Calculator (`+3` removed):** Computes pure rounded-up weight `ceil(v * d * 100) / 100` with no `+3` allowance.
- **Rod shape UX:** Thickness/Wall is disabled and not required when **Rod** is selected (since rod volume only uses OD and Length).
- **Mobile-first SQFT cards:** Each quote line renders as a clean rounded card instead of a horizontally scrolling table.
- **Native numeric input:** Decimal-pad and number-pad keyboards include a **Done** toolbar button.

## Project Structure
- `SalesTools.xcodeproj/` — Ready-to-open Xcode project + shared `SalesTools` scheme.
- `project.yml` — Optional [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec to regenerate the project if needed.
- `SalesTools/`
  - `SalesToolsApp.swift` — App entry point and navigation/tab bar styling.
  - `Theme/AppTheme.swift` — Brand colors (`#0f172a` navy, `#2563eb` blue, `#15803d` green, `#b91c1c` red, `#eef2f6` background).
  - `Models/Material.swift` — All 30 exact materials and Imperial/Metric densities from `materials.js`.
  - `Models/Calculators.swift` — Pure calculation engine for all 3 tabs.
  - `Views/`
    - `ContentView.swift` — 3-tab `TabView` (`Margin & Conv.`, `Weight`, `SQFT`).
    - `Components.swift` — Reusable card, result box, numeric field, clear button, and keyboard toolbar components.
    - `MarginConversionsView.swift` — Increase/Decrease (3 rows), Margin Calculator, and MM to Inches (6 rows).
    - `WeightCalculatorView.swift` — Units, Shape, all 30 Materials, pure weight output, and density/volume breakdown.
    - `SQFTCalculatorView.swift` — Total Sheets, Sheet Price (with amber margin hint), dynamic line-item cards, and Summary.
  - `Assets.xcassets/` — AppIcon and AccentColor placeholders.
- `SalesToolsTests/CalculationTests.swift` — XCTest unit tests covering all calculators (including no `+3` weight and all 6 margin input pairs).

## How to Open & Run in Xcode (Mac)
1. Unzip `SalesTools-iOS.zip`.
2. Double-click `SalesTools/SalesTools.xcodeproj` to open in **Xcode 15+**.
3. Select the **SalesTools** target → **Signing & Capabilities** → choose your **Team** (and change `com.example.SalesTools` to a unique bundle identifier if running on a physical device).
4. Pick an iOS 17+ Simulator (or your connected iPhone/iPad) and press **Run** (`⌘R`).
5. Press **Test** (`⌘U`) to run `CalculationTests.swift`.

### Optional: Regenerate with XcodeGen
If you prefer XcodeGen:
```bash
brew install xcodegen
cd SalesTools
xcodegen generate
open SalesTools.xcodeproj
```

## How to Run in Swift Playgrounds (iPad / iPhone)
1. Unzip `SalesTools-iOS.zip` in the **Files** app.
2. Open **Swift Playgrounds** and tap **New App** (App template).
3. Copy the `.swift` files from `SalesTools/` (everything except `SalesToolsTests/`) into your new Swift Playgrounds app project, replacing the default `MyApp.swift` with `SalesToolsApp.swift`.
4. Tap **Run** to launch the app directly on your iPad or iPhone.

## Note on Verification
This project was generated in a Linux environment without Xcode installed. All Swift files, `project.pbxproj` references, brace/paren balance, and all 30 material densities were verified programmatically against your uploaded `materials.js` and `script.js`.
