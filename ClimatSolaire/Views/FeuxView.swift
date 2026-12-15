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
    @State private var vm = FeuxViewModel()

    var cleChargement: String { "\(lieu.latitude)-\(lieu.longitude)-\(vm.jours)" }

    var body: some View {
        @Bindable var vm = vm
        VStack(spacing: 10) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            Picker("Période", selection: $vm.jours) {
                ForEach(1...5, id: \.self) { Text("\($0) j").tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            if vm.chargement {
                ProgressView("Chargement…")
            } else if let erreur = vm.erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") {
                    Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                }
            } else {
                Text("\(vm.feux.count) détection(s) sur les \(vm.jours) derniers jours")
                    .font(.subheadline)
                if let actif = vm.jourLePlusActif, let fort = vm.feuLePlusIntense {
                    Text("Jour le plus actif : \(actif.date) (\(actif.nombre)) · Feu le plus intense : \(Int(fort.puissance)) MW")
                        .font(.footnote)
                }
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: lieu.latitude, longitude: lieu.longitude),
                    span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2)))) {
                    ForEach(vm.feux.prefix(300)) { feu in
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
        .task(id: cleChargement) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { FeuxView().environment(LieuStore()) }
