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
        VStack(spacing: 16) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache = vm.messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
            Stepper("Puissance : \(vm.puissance, specifier: "%.1f") kWc",
                    value: $vm.puissance, in: 1...20, step: 0.5)
                .padding(.horizontal)
            Stepper("Coût : \(Int(vm.coutParKWc)) €/kWc",
                    value: $vm.coutParKWc, in: 1000...5000, step: 100)
                .padding(.horizontal)
            VStack(alignment: .leading) {
                Text("Autoconsommation : \(Int(vm.autoconsommation * 100)) %")
                Slider(value: $vm.autoconsommation, in: 0...1, step: 0.05)
            }
            .padding(.horizontal)

            if vm.chargement {
                ProgressView("Chargement…")
            } else if let erreur = vm.erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") {
                    Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                }
            } else if let gain = vm.gain {
                Text(String(format: "Investissement : %.0f €", vm.investissement))
                Text(String(format: "Gain : %.0f € par an", gain))
                if let annees = vm.anneesRetour {
                    Text(String(format: "Retour en %.1f ans", annees)).font(.title.bold())
                }
            }

            Text("Hypothèses : \(Int(vm.autoconsommation * 100)) % d'autoconsommation, prix dans Prix.swift")
                .font(.footnote).foregroundStyle(.secondary)
            Text("Sources : NASA POWER (ensoleillement), CRE (tarif bleu), EDF OA (rachat du surplus).")
                .font(.footnote).foregroundStyle(.secondary)
            Spacer()
        }
        .task(id: lieu.latitude) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { RentabiliteView().environment(LieuStore()).environment(FavorisStore()) }
