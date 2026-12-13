//
//  Calculs.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

enum Calculs {
    // Moyennes annuelles : clés AAAA13, on ignore -999 (donnée manquante)
    static func moyennesAnnuelles(_ t2m: [String: Double]) -> [Int: Double] {
        var resultat: [Int: Double] = [:]
        for (cle, valeur) in t2m where cle.hasSuffix("13") && valeur != -999 {
            if let annee = Int(cle.prefix(4)) {
                resultat[annee] = valeur
            }
        }
        return resultat
    }

    static func moyenne(de annees: ClosedRange<Int>, dans moyennes: [Int: Double]) -> Double? {
        let valeurs = annees.compactMap { moyennes[$0] }
        guard !valeurs.isEmpty else { return nil }
        return valeurs.reduce(0, +) / Double(valeurs.count)
    }

    // Écart entre 2016-2025 et 1981-1990
    static func ecart(_ t2m: [String: Double]) -> Double? {
        let m = moyennesAnnuelles(t2m)
        guard let debut = moyenne(de: 1981...1990, dans: m),
              let fin = moyenne(de: 2016...2025, dans: m) else { return nil }
        return fin - debut
    }
}
