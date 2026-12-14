//
//  FavorisMenu.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct FavorisMenu: View {
    @Environment(LieuStore.self) private var lieu
    @Environment(FavorisStore.self) private var favoris
    @State private var gestionOuverte = false
    
    
    var body: some View {
        Menu {
            Button("Ajouter \(lieu.nom)", systemImage: "star") {
                favoris.ajouter(Favori(nom: lieu.nom,
                                       latitude: lieu.latitude,
                                       longitude: lieu.longitude))
            }
            Button("Gérer les favoris", systemImage: "list.bullet") {
                gestionOuverte = true
            }
            if !favoris.favoris.isEmpty {
                Divider()
                ForEach(favoris.favoris) { f in
                    Button(f.nom) {
                        lieu.nom = f.nom
                        lieu.latitude = f.latitude
                        lieu.longitude = f.longitude
                    }
                }
                Divider()
                Button("Retirer \(lieu.nom)", systemImage: "trash", role: .destructive) {
                    favoris.retirer(nom: lieu.nom)
                }
            }
        } label: {
            Image(systemName: "line.3.horizontal")
        }
        .sheet(isPresented: $gestionOuverte) { FavorisView() }
    }
}
