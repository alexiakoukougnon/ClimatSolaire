//
//  RechauffementView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI

struct RechauffementView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var temperatures: [String: Double] = [:]
    @State private var erreur: String?
    @State private var chargement = false
    @State private var messageCache: String?

    var body: some View {
        VStack(spacing: 12) {
            Text("Lieu : \(lieu.nom)").font(.headline)
            if let messageCache {
                Text(messageCache).font(.footnote).foregroundStyle(.orange)
            }
            if chargement {
                ProgressView("Chargement…")
            } else if let erreur {
                Text(erreur).foregroundStyle(.red)
                Button("Réessayer") { Task { await charger() } }
            } else {
                if let ecart = Calculs.ecart(temperatures) {
                    Text(String(format: "%+.1f °C depuis 1981-1990", ecart))
                }
            }
        }
        .task { await charger() }
    }

    func charger() async {
        chargement = true
        erreur = nil
        messageCache = nil
        do {
            temperatures = try await NasaPowerService()
                .temperatures(latitude: lieu.latitude, longitude: lieu.longitude)
            CacheNasa.ecrire(temperatures, lat: lieu.latitude, lon: lieu.longitude)
        } catch {
            if let sauvegarde = CacheNasa.lire(lat: lieu.latitude, lon: lieu.longitude) {
                temperatures = sauvegarde
                messageCache = "Pas de connexion : données enregistrées affichées."
            } else {
                erreur = "Impossible de charger les données."
            }
        }
        chargement = false
    }
}

#Preview { RechauffementView().environment(LieuStore()) }
