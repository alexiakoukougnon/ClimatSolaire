//
//  Prix.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

enum Prix {
    // ⚠️ Valeurs d'exemple : vérifie-les sur les sites officiels et note la source + la date dans le README.
    static let electriciteKWh = 0.19        // €/kWh, tarif réglementé bleu (source : CRE)
    static let rachatSurplusKWh = 0.04      // €/kWh, tarif d'achat du surplus (source : arrêté tarifaire / EDF OA)
    static let installationParKWc = 2500.0  // €/kWc posé (source : ordre de grandeur donné par le sujet)
    static let autoconsommation = 0.4       // 40 % de la production consommée sur place (hypothèse)
}
