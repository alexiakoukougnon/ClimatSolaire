//
//  LieuToolbar.swift
//  ClimatSolaire
//
//  Created by tplocal on 14/12/2026.
//

import SwiftUI

// Ajoute à un écran la loupe de recherche de lieu et le menu des favoris.
struct LieuToolbar: ViewModifier {
    @State private var rechercheOuverte = false

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Lieu", systemImage: "magnifyingglass") { rechercheOuverte = true }
                    FavorisMenu()
                }
            }
            .sheet(isPresented: $rechercheOuverte) { LieuRechercheView() }
    }
}

extension View {
    func lieuToolbar() -> some View { modifier(LieuToolbar()) }
}
