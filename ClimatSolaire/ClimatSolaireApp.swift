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
    var body: some Scene {
        WindowGroup {
            RootView().environment(lieu)
        }
    }
}
