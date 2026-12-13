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
    /// Irradiation moyenne annuelle en kWh/m²/jour, sur les années complètes 2015-2025.
    func irradiationMoyenne(latitude: Double, longitude: Double) async throws -> Double {
        let adresse = "https://power.larc.nasa.gov/api/temporal/monthly/point"
            + "?parameters=ALLSKY_SFC_SW_DWN&community=RE"
            + "&longitude=\(longitude)&latitude=\(latitude)"
            + "&start=2015&end=2025&format=JSON"
        guard let url = URL(string: adresse) else { throw URLError(.badURL) }
        let (donnees, _) = try await URLSession.shared.data(from: url)
        let reponse = try JSONDecoder().decode(SolaireReponse.self, from: donnees)

        // Moyennes annuelles = clés « AAAA13 », on ignore -999 (donnée manquante)
        let valeurs = reponse.properties.parameter.irradiation
            .filter { $0.key.hasSuffix("13") && $0.value != -999 }
            .map { $0.value }
        guard !valeurs.isEmpty else { throw URLError(.cannotParseResponse) }
        return valeurs.reduce(0, +) / Double(valeurs.count)
    }
}
