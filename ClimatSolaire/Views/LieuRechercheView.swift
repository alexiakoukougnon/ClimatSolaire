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
                Button {
                    choisir(item)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name ?? "Lieu sans nom").font(.headline)
                        if let detail = item.placemark.title {
                            Text(detail).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .overlay {
                if resultats.isEmpty {
                    if texte.isEmpty {
                        ContentUnavailableView("Cherche une ville",
                                               systemImage: "magnifyingglass",
                                               description: Text("Tape le nom d'une ville ou d'une adresse."))
                    } else {
                        ContentUnavailableView.search(text: texte)
                    }
                }
            }
            .searchable(text: $texte, prompt: "Ville ou adresse")
            .onSubmit(of: .search) { Task { await chercher() } }
            .task(id: texte) {
                guard !texte.isEmpty else { resultats = []; return }
                try? await Task.sleep(for: .milliseconds(300))
                if Task.isCancelled { return }
                await chercher()
            }
            .navigationTitle("Choisir un lieu")
        }
    }

    func chercher() async {
        let requete = MKLocalSearch.Request()
        requete.naturalLanguageQuery = texte
        let reponse = try? await MKLocalSearch(request: requete).start()
        if Task.isCancelled { return }
        resultats = reponse?.mapItems ?? []
    }

    func choisir(_ item: MKMapItem) {
        lieu.nom = item.name ?? texte
        lieu.latitude = item.placemark.coordinate.latitude
        lieu.longitude = item.placemark.coordinate.longitude
        dismiss()
    }
}
