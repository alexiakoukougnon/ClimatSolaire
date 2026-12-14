//
//  RentabiliteView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct RentabiliteView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var puissance = 3.0
    @State private var irradiation: Double?
    @State private var erreur: String?
    @State private var chargement = false
    @State private var autoconsommation = Prix.autoconsommation
    @State private var coutParKWc = Prix.installationParKWc
    @State private var messageCache: String?

    var production: Double? {
        guard let irradiation else { return nil }
        return Calculs.productionAnnuelle(irradiation: irradiation, puissanceKWc: puissance)
    }
    var gain: Double? {
        guard let production else { return nil }
        return Calculs.gainAnnuel(production: production,
                                  autoconsommation: autoconsommation,
                                  prixElectricite: Prix.electriciteKWh,
                                  prixRachat: Prix.rachatSurplusKWh)
    }
    var investissement: Double { puissance * coutParKWc }

    var body: some View {
        VStack(spacing: 16) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
            Stepper("Puissance : \(puissance, specifier: "%.1f") kWc",
                    value: $puissance, in: 1...20, step: 0.5)
                .padding(.horizontal)
            Stepper("Coût : \(Int(coutParKWc)) €/kWc", value: $coutParKWc, in: 1000...5000, step: 100)
                .padding(.horizontal)
            VStack(alignment: .leading) {
                Text("Autoconsommation : \(Int(autoconsommation * 100)) %")
                Slider(value: $autoconsommation, in: 0...1, step: 0.05)
            }
            .padding(.horizontal)

            if chargement {
                ProgressView("Chargement…")
            } else if let erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") { Task { await charger() } }
            } else if let gain {
                Text(String(format: "Investissement : %.0f €", investissement))
                Text(String(format: "Gain : %.0f € par an", gain))
                if let annees = Calculs.anneesRetour(investissement: investissement, gain: gain) {
                    Text(String(format: "Retour en %.1f ans", annees)).font(.title.bold())
                }
            }

            Text("Hypothèses : \(Int(autoconsommation * 100)) % d'autoconsommation, prix dans Prix.swift")
                .font(.footnote).foregroundStyle(.secondary)
            Text("Sources : NASA POWER (ensoleillement), CRE (tarif bleu), EDF OA (rachat du surplus).")
                .font(.footnote).foregroundStyle(.secondary)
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

#Preview { RentabiliteView().environment(LieuStore()).environment(FavorisStore()) }
