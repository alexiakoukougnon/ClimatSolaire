//
//  SolaireView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct SolaireView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var vm = SolaireViewModel()

    var body: some View {
        @Bindable var vm = vm
        VStack(spacing: 16) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache = vm.messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
            Stepper("Puissance : \(vm.puissance, specifier: "%.1f") kWc",
                    value: $vm.puissance, in: 1...20, step: 0.5)
                .padding(.horizontal)
            if vm.chargement {
                ProgressView("Chargement…")
            } else if let erreur = vm.erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") {
                    Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                }
            } else if let irradiation = vm.irradiation, let production = vm.production {
                Text(String(format: "Irradiation : %.2f kWh/m²/jour", irradiation))
                Text(String(format: "%.0f kWh par an", production))
                    .font(.title.bold())
                Text("Source : NASA POWER, moyenne 2015-2025, rendement 75 %")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .task(id: lieu.latitude) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { SolaireView().environment(LieuStore()) }
