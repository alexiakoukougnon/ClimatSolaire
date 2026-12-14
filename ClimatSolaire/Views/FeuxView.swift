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
    @State private var jours = 3
    @State private var erreur: String?
    @State private var chargement = false

    var cleChargement: String { "\(lieu.latitude)-\(lieu.longitude)-\(jours)" }

    var body: some View {
        VStack(spacing: 10) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            Picker("Période", selection: $jours) {
                ForEach(1...5, id: \.self) { Text("\($0) j").tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            if chargement {
                ProgressView("Chargement…")
            } else if let erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") { Task { await charger() } }
            } else {
                Text("\(feux.count) détection(s) sur les \(jours) derniers jours")
                    .font(.subheadline)
                if let actif = Calculs.jourLePlusActif(feux),
                   let fort = Calculs.feuLePlusIntense(feux) {
                    Text("Jour le plus actif : \(actif.date) (\(actif.nombre)) · Feu le plus intense : \(Int(fort.puissance)) MW")
                        .font(.footnote)
                }
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: lieu.latitude, longitude: lieu.longitude),
                    span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2)))) {
                    ForEach(feux.prefix(300)) { feu in
                        Marker("\(Int(feu.puissance)) MW", systemImage: "flame.fill",
                               coordinate: CLLocationCoordinate2D(latitude: feu.latitude,
                                                                  longitude: feu.longitude))
                        .tint(.red)
                    }
                }
                .id(cleChargement)
                .frame(minHeight: 250)
                Text("Source : NASA FIRMS (VIIRS NOAA-21). Une détection est un pixel chaud, pas forcément un incendie. Carte limitée à 300 points.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .task(id: cleChargement) { await charger() }
    }

    func charger() async {
        chargement = true
        erreur = nil
        do {
            feux = try await FeuxService()
                .feux(latitude: lieu.latitude, longitude: lieu.longitude, jours: jours)
        } catch {
            erreur = "Impossible de charger les feux (clé FIRMS ou réseau)."
        }
        chargement = false
    }
}

#Preview { FeuxView().environment(LieuStore()) }
