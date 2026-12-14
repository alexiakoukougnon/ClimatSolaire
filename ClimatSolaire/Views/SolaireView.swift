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
    @State private var messageCache: String?

    var production: Double? {
        guard let irradiation else { return nil }
        return Calculs.productionAnnuelle(irradiation: irradiation, puissanceKWc: puissance)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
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
        messageCache = nil
        if let sauvegarde = CacheNasa.lireIrradiation(lat: lieu.latitude, lon: lieu.longitude) {
            irradiation = sauvegarde
            messageCache = "Données déjà enregistrées (cache) : aucune requête réseau."
            Task {
                try? await Task.sleep(for: .seconds(2))
                messageCache = nil
            }
            chargement = false
            return
        }
        do {
            let valeur = try await SolaireService()
                .irradiationMoyenne(latitude: lieu.latitude, longitude: lieu.longitude)
            irradiation = valeur
            CacheNasa.ecrireIrradiation(valeur, lat: lieu.latitude, lon: lieu.longitude)
        } catch {
            erreur = "Impossible de charger les données (pas de connexion ?)."
        }
        chargement = false
    }
}

#Preview { SolaireView().environment(LieuStore()) }
