//
//  NasaPowerService.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct NasaPowerService {
    func temperatures(latitude: Double, longitude: Double) async throws -> [String: Double] {
        let texte = "https://power.larc.nasa.gov/api/temporal/monthly/point?parameters=T2M&community=RE&latitude=\(latitude)&longitude=\(longitude)&start=1981&end=2025&format=JSON"
        guard let url = URL(string: texte) else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let reponse = try JSONDecoder().decode(NasaReponse.self, from: data)
        return reponse.properties.parameter.T2M
    }
}
