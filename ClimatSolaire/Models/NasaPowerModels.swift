//
//  NasaPowerModels.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct NasaReponse: Codable {
    let properties: NasaProperties
}

struct NasaProperties: Codable {
    let parameter: NasaParameter
}

struct NasaParameter: Codable {
    let T2M: [String: Double]
}
