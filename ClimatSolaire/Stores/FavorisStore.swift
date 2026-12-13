//
//  FavorisStore.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation
import Observation

struct Favori: Codable, Identifiable {
    var id: String { nom }
    let nom: String
    let latitude: Double
    let longitude: Double
}

@Observable
final class FavorisStore {
    private(set) var favoris: [Favori] = []
    private let cle = "favoris"

    init() {
        if let data = UserDefaults.standard.data(forKey: cle),
           let liste = try? JSONDecoder().decode([Favori].self, from: data) {
            favoris = liste
        }
    }

    func ajouter(_ favori: Favori) {
        guard !favoris.contains(where: { $0.nom == favori.nom }) else { return }
        favoris.append(favori)
        sauvegarder()
    }

    func retirer(nom: String) {
        favoris.removeAll { $0.nom == nom }
        sauvegarder()
    }

    private func sauvegarder() {
        if let data = try? JSONEncoder().encode(favoris) {
            UserDefaults.standard.set(data, forKey: cle)
        }
    }
}
