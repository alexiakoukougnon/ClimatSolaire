//
//  SolaireService.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct SolaireReponse: Codable {
    let properties: Proprietes

    struct Proprietes: Codable {
        let parameter: Parametre
    }
    struct Parametre: Codable {
        let irradiation: [String: Double]

        enum CodingKeys: String, CodingKey {
            case irradiation = "ALLSKY_SFC_SW_DWN"
        }
    }
}

struct SolaireService {
    func irradiationMoyenne(latitude: Double, longitude: Double) async throws -> Double {
        let adresse = "https://power.larc.nasa.gov/api/temporal/monthly/point"
            + "?parameters=ALLSKY_SFC_SW_DWN&community=RE"
            + "&longitude=\(longitude)&latitude=\(latitude)"
            + "&start=2015&end=2025&format=JSON"
        guard let url = URL(string: adresse) else { throw URLError(.badURL) }
        let (donnees, _) = try await URLSession.shared.data(from: url)
        return try Self.moyenne(depuis: donnees)
    }

    // Décode le JSON et calcule la moyenne annuelle. Testable sans réseau.
    static func moyenne(depuis donnees: Data) throws -> Double {
        let reponse = try JSONDecoder().decode(SolaireReponse.self, from: donnees)
        let valeurs = reponse.properties.parameter.irradiation
            .filter { $0.key.hasSuffix("13") && $0.value != -999 }
            .map { $0.value }
        guard !valeurs.isEmpty else { throw URLError(.cannotParseResponse) }
        return valeurs.reduce(0, +) / Double(valeurs.count)
    }
}
