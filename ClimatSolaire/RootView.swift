import SwiftUI

enum AppTab: Hashable { case rechauffement, solaire, rentabilite, feux }

struct RootView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var selectedTab: AppTab = .rechauffement

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {RechauffementView()}
                .tabItem { Label("Réchauffement", systemImage: "thermometer.sun") }
                .tag(AppTab.rechauffement)
            NavigationStack { NavigationStack { SolaireView() }}
                .tabItem { Label("Solaire", systemImage: "sun.max") }
                .tag(AppTab.solaire)
            NavigationStack {NavigationStack { RentabiliteView() }}
                .tabItem { Label("Rentabilité", systemImage: "eurosign.circle") }
                .tag(AppTab.rentabilite)
            NavigationStack { FeuxView()}
                .tabItem { Label("Feux", systemImage: "flame") }
                .tag(AppTab.feux)
        }
    }
}

#Preview { RootView().environment(LieuStore()) }
