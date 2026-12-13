//
//  LieuRechercheView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI
import MapKit

struct LieuRechercheView: View {
    @Environment(LieuStore.self) private var lieu
    @Environment(\.dismiss) private var dismiss
    @State private var texte = ""
    @State private var resultats: [MKMapItem] = []

    var body: some View {
        NavigationStack {
            List(resultats, id: \.self) { item in
                Button(item.name ?? "Lieu sans nom") {
                    choisir(item)
                }
            }
            .searchable(text: $texte, prompt: "Ville ou adresse")
            .onSubmit(of: .search) { Task { await chercher() } }
            .navigationTitle("Choisir un lieu")
        }
    }

    func chercher() async {
        let requete = MKLocalSearch.Request()
        requete.naturalLanguageQuery = texte
        let reponse = try? await MKLocalSearch(request: requete).start()
        resultats = reponse?.mapItems ?? []
    }

    func choisir(_ item: MKMapItem) {
        lieu.nom = item.name ?? texte
        lieu.latitude = item.placemark.coordinate.latitude
        lieu.longitude = item.placemark.coordinate.longitude
        dismiss()
    }
}
