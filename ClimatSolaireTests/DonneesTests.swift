//
//  DonneesTests.swift
//  ClimatSolaireTests
//
//  Created by tplocal on 14/12/2026.
//

import Foundation
import Testing
@testable import ClimatSolaire

// MARK: - T2M (NASA POWER), sans réseau
@MainActor
struct T2MTests {
    // Faux JSON NASA : un mois (198101), deux moyennes annuelles (clés 13) dont une manquante (-999)
    let fauxJSON = """
    {"properties": {"parameter": {"T2M": {
        "198101": 5.0, "198113": 10.5, "198213": -999
    }}}}
    """

    @Test func decodageDuJSON() throws {
        let reponse = try JSONDecoder().decode(NasaReponse.self, from: Data(fauxJSON.utf8))
        let t2m = reponse.properties.parameter.T2M
        #expect(t2m.count == 3)
        #expect(t2m["198113"] == 10.5)
        #expect(t2m["198213"] == -999)
    }

    @Test func decodagePuisMoyennesAnnuelles() throws {
        let reponse = try JSONDecoder().decode(NasaReponse.self, from: Data(fauxJSON.utf8))
        let m = Calculs.moyennesAnnuelles(reponse.properties.parameter.T2M)
        #expect(m[1981] == 10.5)   // clé 13 gardée
        #expect(m[1982] == nil)    // -999 ignoré
        #expect(m.count == 1)      // clé mensuelle 198101 ignorée
    }

    @Test func jsonSansT2MLeveUneErreur() {
        let mauvais = Data(#"{"properties":{"parameter":{}}}"#.utf8)
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(NasaReponse.self, from: mauvais)
        }
    }

    @Test func moyenneSurUnePeriode() {
        let m: [Int: Double] = [1981: 10, 1982: 12]
        #expect(Calculs.moyenne(de: 1981...1982, dans: m) == 11)
        #expect(Calculs.moyenne(de: 2000...2001, dans: m) == nil)   // aucune année connue
    }
}

// MARK: - CSV FIRMS, sans réseau

struct FeuxTests {
    // En-tête réel d'un CSV FIRMS VIIRS (colonnes utiles : latitude, longitude, acq_date, frp)
    let entete = "latitude,longitude,bright_ti4,scan,track,acq_date,acq_time,satellite,instrument,confidence,version,bright_ti5,frp,daynight"

    // Fabrique une ligne de CSV avec seulement les champs qui nous intéressent
    func ligne(lat: String, lon: String, date: String, frp: String) -> String {
        "\(lat),\(lon),330.1,0.4,0.4,\(date),0123,N21,VIIRS,n,2.0NRT,290.0,\(frp),N"
    }

    // 3 feux : 1 le 10/12, 2 le 11/12 (dont le plus intense : 12,0 MW)
    var csv: String {
        [entete,
         ligne(lat: "44.1", lon: "1.2", date: "2026-12-10", frp: "5.5"),
         ligne(lat: "44.2", lon: "1.3", date: "2026-12-11", frp: "12.0"),
         ligne(lat: "44.3", lon: "1.4", date: "2026-12-11", frp: "3.0")]
            .joined(separator: "\n")
    }

    @Test func lectureDuCSV() throws {
        let feux = try FeuxService.lire(csv: csv)
        #expect(feux.count == 3)
        #expect(feux[0].latitude == 44.1)
        #expect(feux[0].longitude == 1.2)
        #expect(feux[0].date == "2026-12-10")
        #expect(feux[0].puissance == 5.5)
    }

    @Test func ligneInvalideIgnoree() throws {
        let c = [entete,
                 ligne(lat: "44.1", lon: "1.2", date: "2026-12-10", frp: "5.5"),
                 ligne(lat: "44.2", lon: "1.3", date: "2026-12-11", frp: ""),    // frp vide
                 "n'importe quoi"]                                               // ligne trop courte
            .joined(separator: "\n")
        let feux = try FeuxService.lire(csv: c)
        #expect(feux.count == 1)
    }

    @Test func csvVideDonneListeVide() throws {
        #expect(try FeuxService.lire(csv: "").isEmpty)
        #expect(try FeuxService.lire(csv: entete).isEmpty)   // en-tête seul
    }

    @Test func colonneManquanteLeveUneErreur() {
        let sansFrp = "latitude,longitude,acq_date\n44.1,1.2,2026-12-10"
        #expect(throws: URLError.self) { try FeuxService.lire(csv: sansFrp) }
    }

    @Test func jourLePlusActif() throws {
        let feux = try FeuxService.lire(csv: csv)
        let jour = Calculs.jourLePlusActif(feux)
        #expect(jour?.date == "2026-12-11")
        #expect(jour?.nombre == 2)
    }

    @Test func feuLePlusIntense() throws {
        let feux = try FeuxService.lire(csv: csv)
        let max = Calculs.feuLePlusIntense(feux)
        #expect(max?.puissance == 12.0)
        #expect(max?.date == "2026-12-11")
    }

    @Test func sansFeuxPasDeResultat() {
        #expect(Calculs.jourLePlusActif([]) == nil)
        #expect(Calculs.feuLePlusIntense([]) == nil)
    }
}

