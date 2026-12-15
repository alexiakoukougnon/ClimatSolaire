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
        ScrollView {
            VStack(spacing: 16) {
                Label(lieu.nom, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let messageCache = vm.messageCache {
                    Label(messageCache, systemImage: "externaldrive")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
                Stepper("Puissance : \(vm.puissance, specifier: "%.1f") kWc",
                        value: $vm.puissance, in: 1...20, step: 0.5)
                    .carte()

                if vm.chargement {
                    ProgressView("Chargement…").padding(.top, 30)
                } else if let erreur = vm.erreur {
                    Label(erreur, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                    Button("Réessayer") {
                        Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                } else if let irradiation = vm.irradiation, let production = vm.production {
                    VStack(spacing: 4) {
                        Image(systemName: "sun.max.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.orange)
                        Text(String(format: "%.0f kWh", production))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                        Text("par an")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(String(format: "Irradiation : %.2f kWh/m²/jour", irradiation))
                            .font(.footnote)
                            .padding(.top, 4)
                    }
                    .carte(.orange)
                    .accessibilityElement(children: .combine)

                    Text("Source : NASA POWER, moyenne 2015-2025, rendement 75 %")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Solaire")
        .task(id: lieu.latitude) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { SolaireView().environment(LieuStore()) }
