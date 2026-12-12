import SwiftUI

enum AppTab: Hashable { case rechauffement, solaire, rentabilite, feux }

struct RootView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var selectedTab: AppTab = .rechauffement

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { Text("Lieu : \(lieu.nom)")}
                .tabItem { Label("Réchauffement", systemImage: "thermometer.sun") }
                .tag(AppTab.rechauffement)
            NavigationStack { Text("Écran Solaire") }
                .tabItem { Label("Solaire", systemImage: "sun.max") }
                .tag(AppTab.solaire)
            NavigationStack { Text("Écran Rentabilité") }
                .tabItem { Label("Rentabilité", systemImage: "eurosign.circle") }
                .tag(AppTab.rentabilite)
            NavigationStack { Text("Écran Feux") }
                .tabItem { Label("Feux", systemImage: "flame") }
                .tag(AppTab.feux)
        }
    }
}

#Preview { RootView().environment(LieuStore()) }
