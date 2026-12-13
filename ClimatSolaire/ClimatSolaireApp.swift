//
//  ClimatSolaireApp.swift
//  ClimatSolaire
//
//  Created by tplocal on 24/11/2026.
//

import SwiftUI

@main
struct ClimatSolaireApp: App {

    @State private var lieu = LieuStore()
    @State private var favoris = FavorisStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(lieu)
                .environment(favoris)
        }
    }
}
