//
//  RentabiliteView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct RentabiliteView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var vm = RentabiliteViewModel()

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

                VStack(spacing: 12) {
                    Stepper("Puissance : \(vm.puissance, specifier: "%.1f") kWc",
                            value: $vm.puissance, in: 1...20, step: 0.5)
                    Stepper("Coût : \(Int(vm.coutParKWc)) €/kWc",
                            value: $vm.coutParKWc, in: 1000...5000, step: 100)
                    VStack(alignment: .leading) {
                        Text("Autoconsommation : \(Int(vm.autoconsommation * 100)) %")
                        Slider(value: $vm.autoconsommation, in: 0...1, step: 0.05)
                            .tint(.orange)
                    }
                }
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
                } else if let gain = vm.gain {
                    if let annees = vm.anneesRetour {
                        VStack(spacing: 4) {
                            Image(systemName: "eurosign.circle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.green)
                            Text(String(format: "%.1f ans", annees))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                            Text("pour rentabiliser l'installation")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .carte(.green)
                        .accessibilityElement(children: .combine)
                    }
                    HStack(spacing: 12) {
                        VStack(spacing: 2) {
                            Text("Investissement").font(.caption).foregroundStyle(.secondary)
                            Text(String(format: "%.0f €", vm.investissement)).font(.title3.bold())
                        }
                        .carte(.blue)
                        .accessibilityElement(children: .combine)
                        VStack(spacing: 2) {
                            Text("Gain par an").font(.caption).foregroundStyle(.secondary)
                            Text(String(format: "%.0f €", gain)).font(.title3.bold())
                        }
                        .carte(.green)
                        .accessibilityElement(children: .combine)
                    }
                }

                Text("Hypothèses : \(Int(vm.autoconsommation * 100)) % d'autoconsommation, prix dans Prix.swift")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("Sources : NASA POWER (ensoleillement), CRE (tarif bleu), EDF OA (rachat du surplus).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Rentabilité")
        .task(id: lieu.latitude) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { RentabiliteView().environment(LieuStore()).environment(FavorisStore()) }
