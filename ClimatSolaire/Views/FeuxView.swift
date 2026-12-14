//
//  FeuxView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI
import MapKit

struct FeuxView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var feux: [Feu] = []
    @State private var erreur: String?
    @State private var chargement = false

    var body: some View {
        VStack(spacing: 12) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if chargement {
                ProgressView("Chargement…")
            } else if let erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") { Task { await charger() } }
            } else {
                Text("\(feux.count) feu(x) détecté(s) sur les 5 derniers jours")
                    .font(.subheadline)
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: lieu.latitude, longitude: lieu.longitude),
                    span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2)))) {
                    ForEach(feux) { feu in                        Marker("\(Int(feu.puissance)) MW",
                               systemImage: "flame.fill",
                               coordinate: CLLocationCoordinate2D(latitude: feu.latitude,
                                                                  longitude: feu.longitude))
                        .tint(.red)
                    }
                }
                .frame(minHeight: 250)
                Text("Source : NASA FIRMS (VIIRS NOAA-21), carré de 2° autour du lieu. Une détection est un pixel chaud, pas forcément un incendie.").foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .task(id: lieu.latitude) { await charger() }
    }

    func charger() async {
        chargement = true
        erreur = nil
        do {
            feux = try await FeuxService()
                .feux(latitude: lieu.latitude, longitude: lieu.longitude)
        } catch {
            erreur = "Impossible de charger les feux (clé FIRMS ou réseau)."
        }
        chargement = false
    }
}

#Preview { FeuxView().environment(LieuStore()) }
