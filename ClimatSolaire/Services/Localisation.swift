//
//  Localisation.swift
//  ClimatSolaire
//
//  Created by tplocal on 14/12/2026.
//
import CoreLocation
import Observation

// Demande la position de l'appareil et met à jour le lieu partagé.
@Observable
final class Localisation: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    weak var lieu: LieuStore?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func demander() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            break   // refus : on garde le lieu par défaut (Orléans)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse
            || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let position = locations.last else { return }
        CLGeocoder().reverseGeocodeLocation(position) { [weak self] reperes, _ in
            let nom = reperes?.first?.locality ?? "Ma position"
            DispatchQueue.main.async {
                self?.lieu?.nom = nom
                self?.lieu?.latitude = position.coordinate.latitude
                self?.lieu?.longitude = position.coordinate.longitude
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Position indisponible : on garde le lieu actuel.
    }
}
