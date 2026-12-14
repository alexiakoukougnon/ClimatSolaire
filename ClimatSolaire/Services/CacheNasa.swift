//
//  CacheNasa.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

enum CacheNasa {
    static func cle(_ lat: Double, _ lon: Double) -> String {
        "nasa_\(lat)_\(lon)"
    }

    static func lire(lat: Double, lon: Double) -> [String: Double]? {
        guard let data = UserDefaults.standard.data(forKey: cle(lat, lon)) else { return nil }
        return try? JSONDecoder().decode([String: Double].self, from: data)
    }

    static func ecrire(_ t2m: [String: Double], lat: Double, lon: Double) {
        if let data = try? JSONEncoder().encode(t2m) {
            UserDefaults.standard.set(data, forKey: cle(lat, lon))
        }
    }

    // Irradiation solaire : un seul nombre par lieu
    static func cleSolaire(_ lat: Double, _ lon: Double) -> String {
        "solaire_\(lat)_\(lon)"
    }

    static func lireIrradiation(lat: Double, lon: Double) -> Double? {
        UserDefaults.standard.object(forKey: cleSolaire(lat, lon)) as? Double
    }

    static func ecrireIrradiation(_ valeur: Double, lat: Double, lon: Double) {
        UserDefaults.standard.set(valeur, forKey: cleSolaire(lat, lon))
    }
}
