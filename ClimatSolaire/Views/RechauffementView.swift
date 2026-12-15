//
//  RechauffementView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct RechauffementView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var vm = RechauffementViewModel()

    var body: some View {
        VStack(spacing: 12) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache = vm.messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
            if vm.chargement {
                ProgressView("Chargement…")
            } else if let erreur = vm.erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") {
                    Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                }
            } else {
                if let ecart = vm.ecart {
                    Text(String(format: "%+.1f °C depuis 1981-1990", ecart))
                }
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 8) {
                        ForEach(vm.annees, id: \.self) { annee in
                            VStack {
                                Text(String(annee)).font(.caption)
                                Text(String(format: "%.1f °C", vm.moyennes[annee] ?? 0))
                                    .font(.headline)
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding(.horizontal)
                }
            }
            Text("Source : NASA POWER (température à 2 m, moyennes annuelles)")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .task(id: lieu.latitude) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { RechauffementView().environment(LieuStore()).environment(FavorisStore()) }
