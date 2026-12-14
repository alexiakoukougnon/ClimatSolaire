//
//  RechauffementView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct RechauffementView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var temperatures: [String: Double] = [:]
    @State private var erreur: String?
    @State private var chargement = false
    @State private var messageCache: String?

    var moyennes: [Int: Double] { Calculs.moyennesAnnuelles(temperatures) }
    var annees: [Int] { moyennes.keys.sorted() }

    var body: some View {
        VStack(spacing: 12) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
            if chargement {
                ProgressView("Chargement…")
            } else if let erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") { Task { await charger() } }
            } else {
                if let ecart = Calculs.ecart(temperatures) {
                    Text(String(format: "%+.1f °C depuis 1981-1990", ecart))
                }
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 8) {
                        ForEach(annees, id: \.self) { annee in
                            VStack {
                                Text(String(annee)).font(.caption)
                                Text(String(format: "%.1f °C", moyennes[annee] ?? 0))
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
        .task(id: lieu.latitude) { await charger() }
    }

    func charger() async {
        chargement = true
        erreur = nil
        messageCache = nil
        // 1) le cache d'abord : si on a déjà ce lieu, pas de requête
        if let sauvegarde = CacheNasa.lire(lat: lieu.latitude, lon: lieu.longitude) {
            temperatures = sauvegarde
            afficherMessageCache()
            chargement = false
            return
        }
        // 2) sinon le réseau, puis on enregistre dans le cache
        do {
            temperatures = try await NasaPowerService()
                .temperatures(latitude: lieu.latitude, longitude: lieu.longitude)
            CacheNasa.ecrire(temperatures, lat: lieu.latitude, lon: lieu.longitude)
        } catch {
            erreur = "Impossible de charger les données (pas de connexion ?)."
        }
        chargement = false
    }

    // Petit message qui disparaît après 2 secondes
    func afficherMessageCache() {
        messageCache = "Données déjà enregistrées (cache) : aucune requête réseau."
        Task {
            try? await Task.sleep(for: .seconds(2))
            messageCache = nil
        }
    }
}

#Preview { RechauffementView().environment(LieuStore()).environment(FavorisStore()) }
