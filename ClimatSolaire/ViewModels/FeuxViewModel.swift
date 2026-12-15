//
//  FeuxViewModel.swift
//  ClimatSolaire
//
//  Created by tplocal on 15/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class FeuxViewModel {
    var feux: [Feu] = []
    var jours = 3
    var erreur: String?
    var chargement = false

    var jourLePlusActif: (date: String, nombre: Int)? { Calculs.jourLePlusActif(feux) }
    var feuLePlusIntense: Feu? { Calculs.feuLePlusIntense(feux) }

    func charger(latitude: Double, longitude: Double) async {
        chargement = true
        erreur = nil
        do {
            feux = try await FeuxService()
                .feux(latitude: latitude, longitude: longitude, jours: jours)
        } catch {
            erreur = "Impossible de charger les feux (clé FIRMS ou réseau)."
        }
        chargement = false
    }
}
