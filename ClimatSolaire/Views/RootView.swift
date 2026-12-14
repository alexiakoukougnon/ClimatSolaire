import SwiftUI

enum AppTab: Hashable { case rechauffement, solaire, rentabilite, feux }

struct RootView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var localisation = Localisation()
    @State private var selectedTab: AppTab = .rechauffement

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { RechauffementView().lieuToolbar() }
                .tabItem { Label("Réchauffement", systemImage: "thermometer.sun") }
                .tag(AppTab.rechauffement)
            NavigationStack { SolaireView().lieuToolbar() }
                .tabItem { Label("Solaire", systemImage: "sun.max") }
                .tag(AppTab.solaire)
            NavigationStack { RentabiliteView().lieuToolbar() }
                .tabItem { Label("Rentabilité", systemImage: "eurosign.circle") }
                .tag(AppTab.rentabilite)
            NavigationStack { FeuxView().lieuToolbar() }
                .tabItem { Label("Feux", systemImage: "flame") }
                .tag(AppTab.feux)
        }.task {
            localisation.lieu = lieu
            localisation.demander()
        }
    }
}

#Preview { RootView().environment(LieuStore()).environment(FavorisStore()) }
