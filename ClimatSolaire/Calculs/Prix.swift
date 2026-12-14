//
//  Prix.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

enum Prix {
    // Valeurs de départ modifiables dans l'application (écran Rentabilité). Relevées en décembre 2026.
    static let electriciteKWh = 0.2001      // €/kWh TTC, tarif bleu option Base 6 kVA, depuis le 1er août 2026 (CRE, délibération 2026-147)
    static let rachatSurplusKWh = 0.011     // €/kWh HT, arrêté du 1er juin 2026, demandes depuis le 5 juin 2026
    static let installationParKWc = 2500.0  // €/kWc posé (source : ordre de grandeur donné par le sujet)
    static let autoconsommation = 0.4       // 40 % de la production consommée sur place (hypothèse)
}
