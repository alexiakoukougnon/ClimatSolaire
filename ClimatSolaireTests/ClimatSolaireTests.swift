import Foundation
import Testing
@testable import ClimatSolaire

struct CalculsTests {

    // Données de test sans réseau : une température par année, clé AAAA13
    func donnees(avant: Double, apres: Double) -> [String: Double] {
        var t: [String: Double] = [:]
        for annee in 1981...1990 { t["\(annee)13"] = avant }
        for annee in 2016...2025 { t["\(annee)13"] = apres }
        return t
    }

    @Test func moyennesIgnorentLesValeursManquantes() {
        let t = ["198113": 10.0, "198213": -999, "198101": 5.0]
        let m = Calculs.moyennesAnnuelles(t)
        #expect(m[1981] == 10.0)   // clé « 13 » gardée
        #expect(m[1982] == nil)    // -999 ignoré
        #expect(m.count == 1)      // clé mensuelle ignorée
    }

    @Test func ecartDeRechauffement() {
        let ecart = Calculs.ecart(donnees(avant: 10.0, apres: 11.5))
        #expect(ecart != nil)
        #expect(abs((ecart ?? 0) - 1.5) < 0.001)
    }

    @Test func ecartSansDonneesDonneNil() {
        #expect(Calculs.ecart([:]) == nil)
    }

    @Test func productionAnnuelle() {
        // 3 kWh/m²/jour × 365 × 2 kWc × 0,75 = 1642,5 kWh
        let p = Calculs.productionAnnuelle(irradiation: 3.0, puissanceKWc: 2.0)
        #expect(abs(p - 1642.5) < 0.001)
    }

    @Test func gainAnnuel() {
        // 1000 kWh : 400 autoconsommés à 0,20 € + 600 revendus à 0,05 € = 110 €
        let g = Calculs.gainAnnuel(production: 1000, autoconsommation: 0.4,
                                   prixElectricite: 0.20, prixRachat: 0.05)
        #expect(abs(g - 110) < 0.001)
    }

    @Test func anneesDeRetour() {
        let a = Calculs.anneesRetour(investissement: 1100, gain: 110)
        #expect(a != nil)
        #expect(abs((a ?? 0) - 10) < 0.001)
        #expect(Calculs.anneesRetour(investissement: 1100, gain: 0) == nil)
    }
    
    
}

struct SolaireServiceTests {
    // Faux JSON NASA : 2 moyennes annuelles (3,0 et 4,0), une valeur manquante et un mois à ignorer
    let fauxJSON = """
    {"properties": {"parameter": {"ALLSKY_SFC_SW_DWN": {
        "202401": 1.0, "202413": 3.0, "202513": 4.0, "202313": -999
    }}}}
    """

    @Test func moyenneDepuisFauxJSON() throws {
        let m = try SolaireService.moyenne(depuis: Data(fauxJSON.utf8))
        #expect(abs(m - 3.5) < 0.001)
    }

    @Test func jsonSansDonneesLeveUneErreur() {
        let vide = Data(#"{"properties":{"parameter":{"ALLSKY_SFC_SW_DWN":{}}}}"#.utf8)
        #expect(throws: URLError.self) { try SolaireService.moyenne(depuis: vide) }
    }
}
