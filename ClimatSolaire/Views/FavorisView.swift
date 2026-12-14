//
//  FavorisView.swift
//  ClimatSolaire
//
//  Created by tplocal on 14/12/2026.
//

import SwiftUI

struct FavorisView: View {
    @Environment(LieuStore.self) private var lieu
    @Environment(FavorisStore.self) private var favoris
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(favoris.favoris) { f in
                    Button(f.nom) {
                        lieu.nom = f.nom
                        lieu.latitude = f.latitude
                        lieu.longitude = f.longitude
                        dismiss()
                    }
                }
                .onDelete { positions in
                    for position in positions {
                        favoris.retirer(nom: favoris.favoris[position].nom)
                    }
                }
            }
            .overlay {
                if favoris.favoris.isEmpty {
                    ContentUnavailableView("Aucun favori",
                                           systemImage: "star",
                                           description: Text("Ajoute un lieu depuis le menu."))
                }
            }
            .navigationTitle("Mes favoris")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }
}

#Preview { FavorisView().environment(LieuStore()).environment(FavorisStore()) }
