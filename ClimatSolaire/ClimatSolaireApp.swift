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
    @State private var splashVisible = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                RootView()
                    .environment(lieu)
                    .environment(favoris)
                if splashVisible {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.easeOut(duration: 0.4)) { splashVisible = false }
            }
        }
    }
}
