//
//  CarteChoixView.swift
//  ClimatSolaire
//
//  Created by tplocal on 15/12/2026.
//

import SwiftUI
import MapKit

struct CarteChoixView: View {
    @Environment(LieuStore.self) private var lieu
    @Environment(\.dismiss) private var dismiss
    @State private var pointChoisi: CLLocationCoordinate2D?

    var body: some View {
        MapReader { proxy in
            Map(initialPosition: .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: lieu.latitude, longitude: lieu.longitude),
                span: MKCoordinateSpan(latitudeDelta: 4, longitudeDelta: 4)))) {
                if let pointChoisi {
                    Marker("Lieu choisi", coordinate: pointChoisi)
                }
            }
            .gesture(
                LongPressGesture(minimumDuration: 0.5)
                    .sequenced(before: DragGesture(minimumDistance: 0))
                    .onEnded { valeur in
                        guard case .second(true, let glissement?) = valeur,
                              let coordonnee = proxy.convert(glissement.location, from: .local)
                        else { return }
                        pointChoisi = coordonnee
                        Task { await choisir(coordonnee) }
                    }
            )
        }
        .overlay(alignment: .top) {
            Text("Appui long sur la carte pour choisir un lieu")
                .font(.footnote)
                .padding(8)
                .background(.thinMaterial, in: Capsule())
                .padding(.top, 8)
        }
    }

    func choisir(_ coordonnee: CLLocationCoordinate2D) async {
        let position = CLLocation(latitude: coordonnee.latitude, longitude: coordonnee.longitude)
        let marques = try? await CLGeocoder().reverseGeocodeLocation(position)
        lieu.nom = marques?.first?.locality
            ?? marques?.first?.name
            ?? String(format: "%.2f, %.2f", coordonnee.latitude, coordonnee.longitude)
        lieu.latitude = coordonnee.latitude
        lieu.longitude = coordonnee.longitude
        dismiss()
    }
}
