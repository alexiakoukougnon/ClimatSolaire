//
//  FeuxService.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct Feu: Identifiable {
    let id = UUID()
    let latitude: Double
    let longitude: Double
    let date: String
    let puissance: Double   // FRP en MW
}

struct FeuxService {
    /// Feux détectés par satellite (VIIRS) dans un carré autour du lieu, sur les 2 derniers jours.
    func feux(latitude: Double, longitude: Double) async throws -> [Feu] {
        guard let cle = Bundle.main.object(forInfoDictionaryKey: "FIRMS_MAP_KEY") as? String,
              !cle.isEmpty else { throw URLError(.userAuthenticationRequired) }

        let marge = 1.0   // degrés autour du lieu
        let zone = "\(longitude - marge),\(latitude - marge),\(longitude + marge),\(latitude + marge)"
        let adresse = "https://firms.modaps.eosdis.nasa.gov/api/area/csv/\(cle)/VIIRS_NOAA21_NRT/\(zone)/5"
        guard let url = URL(string: adresse) else { throw URLError(.badURL) }

        let (donnees, _) = try await URLSession.shared.data(from: url)
        let texte = String(decoding: donnees, as: UTF8.self)
        
        
        let lignes = texte.split(whereSeparator: \.isNewline).map(String.init)
        guard let entete = lignes.first else { return [] }
        let colonnes = entete.split(separator: ",").map(String.init)
        
        guard let iLat = colonnes.firstIndex(of: "latitude"),
              let iLon = colonnes.firstIndex(of: "longitude"),
              let iDate = colonnes.firstIndex(of: "acq_date"),
              let iFrp = colonnes.firstIndex(of: "frp") else {
            throw URLError(.cannotParseResponse)
        }

        return lignes.dropFirst().compactMap { ligne in
            let c = ligne.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
            guard c.count > max(iLat, iLon, iDate, iFrp),
                  let lat = Double(c[iLat]), let lon = Double(c[iLon]),
                  let frp = Double(c[iFrp]) else { return nil }
            return Feu(latitude: lat, longitude: lon, date: c[iDate], puissance: frp)
        }
    }
}
