import Foundation
import Observation

@MainActor
@Observable
final class SolaireViewModel {
    var puissance = 3.0
    var irradiation: Double?
    var erreur: String?
    var chargement = false
    var messageCache: String?

    var production: Double? {
        guard let irradiation else { return nil }
        return Calculs.productionAnnuelle(irradiation: irradiation, puissanceKWc: puissance)
    }

    func charger(latitude: Double, longitude: Double) async {
        chargement = true
        erreur = nil
        messageCache = nil
        if let sauvegarde = CacheNasa.lireIrradiation(lat: latitude, lon: longitude) {
            irradiation = sauvegarde
            afficherMessageCache()
            chargement = false
            return
        }
        do {
            let valeur = try await SolaireService()
                .irradiationMoyenne(latitude: latitude, longitude: longitude)
            irradiation = valeur
            CacheNasa.ecrireIrradiation(valeur, lat: latitude, lon: longitude)
        } catch {
            erreur = "Impossible de charger les données (pas de connexion ?)."
        }
        chargement = false
    }

    private func afficherMessageCache() {
        messageCache = "Données déjà enregistrées (cache) : aucune requête réseau."
        Task {
            try? await Task.sleep(for: .seconds(2))
            messageCache = nil
        }
    }
}
