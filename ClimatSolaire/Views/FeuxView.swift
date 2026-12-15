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
        VStack(spacing: 12) {
            Label(lieu.nom, systemImage: "mappin.and.ellipse")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Picker("Période", selection: $vm.jours) {
                ForEach(1...5, id: \.self) { Text("\($0) j").tag($0) }
            }
            .pickerStyle(.segmented)

            if vm.chargement {
                ProgressView("Chargement…").padding(.top, 30)
                Spacer()
            } else if let erreur = vm.erreur {
                Label(erreur, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
                Button("Réessayer") {
                    Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                Spacer()
            } else {
                HStack(spacing: 12) {
                    VStack(spacing: 2) {
                        Image(systemName: "flame.fill").foregroundStyle(.red)
                        Text("\(vm.feux.count)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                        Text("détection(s) sur \(vm.jours) j")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .carte(.red)
                    .accessibilityElement(children: .combine)

                    if let actif = vm.jourLePlusActif, let fort = vm.feuLePlusIntense {
                        VStack(spacing: 2) {
                            Image(systemName: "calendar").foregroundStyle(.orange)
                            Text("\(actif.date)").font(.headline)
                            Text("jour le plus actif (\(actif.nombre))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("max \(Int(fort.puissance)) MW").font(.caption.bold())
                        }
                        .carte(.orange)
                        .accessibilityElement(children: .combine)
                    }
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
                .clipShape(RoundedRectangle(cornerRadius: 16))
                Text("Source : NASA FIRMS (VIIRS NOAA-21). Une détection est un pixel chaud, pas forcément un incendie. Carte limitée à 300 points.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .navigationTitle("Feux")
        .task(id: cleChargement) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { FeuxView().environment(LieuStore()) }
