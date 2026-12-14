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

    // Production annuelle estimée en kWh.
    // irradiation : kWh/m²/jour (NASA POWER, ALLSKY_SFC_SW_DWN, moyenne annuelle)
    // puissanceKWc : puissance crête de l'installation
    // rendement : ratio de performance (pertes), 0.75 par hypothèse
    static func productionAnnuelle(irradiation: Double,
                                   puissanceKWc: Double,
                                   rendement: Double = 0.75) -> Double {
        irradiation * 365 * puissanceKWc * rendement
    }
    
    // Gain annuel en € : l'énergie autoconsommée évite d'acheter, le surplus est revendu.
    static func gainAnnuel(production: Double, autoconsommation: Double,
                           prixElectricite: Double, prixRachat: Double) -> Double {
        let autoconsommee = production * autoconsommation
        let surplus = production - autoconsommee
        return autoconsommee * prixElectricite + surplus * prixRachat
    }

    // Années pour amortir l'installation (nil si le gain est nul).
    static func anneesRetour(investissement: Double, gain: Double) -> Double? {
        guard gain > 0 else { return nil }
        return investissement / gain
    }
    
    // Jour avec le plus de détections.
    static func jourLePlusActif(_ feux: [Feu]) -> (date: String, nombre: Int)? {
        let parJour = Dictionary(grouping: feux, by: \.date)
        guard let max = parJour.max(by: { $0.value.count < $1.value.count }) else { return nil }
        return (max.key, max.value.count)
    }

    // Détection la plus intense (puissance radiative FRP).
    static func feuLePlusIntense(_ feux: [Feu]) -> Feu? {
        feux.max(by: { $0.puissance < $1.puissance })
    }
}
