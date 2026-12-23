import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                MarginConversionsView()
            }
            .tabItem {
                Label("Margin & Conv.", systemImage: "percent")
            }

            NavigationStack {
                WeightCalculatorView()
            }
            .tabItem {
                Label("Weight", systemImage: "scalemass")
            }

            NavigationStack {
                SQFTCalculatorView()
            }
            .tabItem {
                Label("SQFT", systemImage: "square.grid.2x2")
            }
        }
        .numberPadToolbar()
    }
}

#Preview {
    ContentView()
}
