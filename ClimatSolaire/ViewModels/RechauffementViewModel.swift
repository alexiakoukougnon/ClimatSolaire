//
//  RechauffementViewModel.swift
//  ClimatSolaire
//
//  Created by tplocal on 15/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class RechauffementViewModel {
    var temperatures: [String: Double] = [:]
    var erreur: String?
    var chargement = false
    var messageCache: String?

    var moyennes: [Int: Double] { Calculs.moyennesAnnuelles(temperatures) }
    var annees: [Int] { moyennes.keys.sorted() }
    var ecart: Double? { Calculs.ecart(temperatures) }

    func charger(latitude: Double, longitude: Double) async {
        chargement = true
        erreur = nil
        messageCache = nil
        if let sauvegarde = CacheNasa.lire(lat: latitude, lon: longitude) {
            temperatures = sauvegarde
            afficherMessageCache()
            chargement = false
            return
        }
        do {
            temperatures = try await NasaPowerService()
                .temperatures(latitude: latitude, longitude: longitude)
            CacheNasa.ecrire(temperatures, lat: latitude, lon: longitude)
        } catch {
            erreur = "Impossible de charger les données (pas de connexion ?)."
        }
        chargement = false
    }

    private func afficherMessageCache() {
        messageCache = "Données déjà enregistrées (cache) : aucune requête réseau."
        Task {
            try? await Task.sleep(for: .seconds(2))
            messageCache = nil
        }
    }
}
