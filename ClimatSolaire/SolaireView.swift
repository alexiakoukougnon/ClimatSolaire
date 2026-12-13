//
//  SolaireView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct SolaireView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var puissance = 3.0
    @State private var irradiation: Double?
    @State private var erreur: String?
    @State private var chargement = false

    var production: Double? {
        guard let irradiation else { return nil }
        return Calculs.productionAnnuelle(irradiation: irradiation, puissanceKWc: puissance)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            Stepper("Puissance : \(puissance, specifier: "%.1f") kWc",
                    value: $puissance, in: 1...20, step: 0.5)
                .padding(.horizontal)
            if chargement {
                ProgressView("Chargement…")
            } else if let erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") { Task { await charger() } }
            } else if let irradiation, let production {
                Text(String(format: "Irradiation : %.2f kWh/m²/jour", irradiation))
                Text(String(format: "%.0f kWh par an", production))
                    .font(.title.bold())
                Text("Source : NASA POWER, moyenne 2015-2025, rendement 75 %")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .task(id: lieu.latitude) { await charger() }
    }

    func charger() async {
        chargement = true
        erreur = nil
        do {
            irradiation = try await SolaireService()
                .irradiationMoyenne(latitude: lieu.latitude, longitude: lieu.longitude)
        } catch {
            erreur = "Impossible de charger les données."
        }
        chargement = false
    }
}

#Preview { SolaireView().environment(LieuStore()) }
