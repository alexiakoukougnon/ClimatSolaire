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
}
