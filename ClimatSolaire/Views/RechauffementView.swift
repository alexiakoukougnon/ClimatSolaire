//
//  RechauffementView.swift
//  ClimatSolaire
//
//  Created by tplocal on 13/12/2026.
//

import SwiftUI
import Charts

struct RechauffementView: View {
    @Environment(LieuStore.self) private var lieu
    @State private var vm = RechauffementViewModel()

    // Bleu (année la plus froide) -> rouge (la plus chaude)
    private func couleur(_ temperature: Double, dans moyennes: [Int: Double]) -> Color {
        guard let mini = moyennes.values.min(), let maxi = moyennes.values.max(),
              maxi > mini else { return .gray }
        let ratio = (temperature - mini) / (maxi - mini)   // 0 = froid, 1 = chaud
        return Color(hue: 0.6 * (1 - ratio), saturation: 0.75, brightness: 0.9)
    }

    private func carteEcart(_ ecart: Double) -> some View {
        let teinte: Color = ecart >= 0 ? .red : .blue
        return VStack(spacing: 4) {
            Image(systemName: ecart >= 0 ? "thermometer.sun.fill" : "thermometer.snowflake")
                .font(.largeTitle)
                .foregroundStyle(teinte)
            Text(String(format: "%+.1f °C", ecart))
                .font(.system(size: 52, weight: .bold, design: .rounded))
                .foregroundStyle(teinte)
            Text("depuis 1981-1990")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(teinte.opacity(0.15), in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        let moyennes = vm.moyennes
        ScrollView {
            VStack(spacing: 16) {
                Label(lieu.nom, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let messageCache = vm.messageCache {
                    Label(messageCache, systemImage: "externaldrive")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
                if vm.chargement {
                    ProgressView("Chargement…").padding(.top, 40)
                } else if let erreur = vm.erreur {
                    Label(erreur, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                    Button("Réessayer") {
                        Task { await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude) }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                } else {
                    if let ecart = vm.ecart {
                        carteEcart(ecart)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Température moyenne par an")
                            .font(.headline)
                        Chart(vm.annees, id: \.self) { annee in
                            LineMark(x: .value("Année", annee),
                                     y: .value("Température (°C)", moyennes[annee] ?? 0))
                                .foregroundStyle(.orange)
                            PointMark(x: .value("Année", annee),
                                      y: .value("Température (°C)", moyennes[annee] ?? 0))
                                .foregroundStyle(.orange)
                                .symbolSize(20)
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .chartXScale(domain: (vm.annees.first ?? 1981)...(vm.annees.last ?? 2025))
                        .chartXAxis {
                            AxisMarks(values: .stride(by: 10)) { valeur in
                                AxisGridLine()
                                AxisValueLabel {
                                    if let a = valeur.as(Int.self) { Text(String(a)) }
                                }
                            }
                        }
                        .frame(height: 180)
                    }
                    .carte()
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 10) {
                        ForEach(vm.annees, id: \.self) { annee in
                            let t = moyennes[annee] ?? 0
                            VStack(spacing: 2) {
                                Text(String(annee)).font(.caption)
                                Text(String(format: "%.1f °C", t)).font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(8)
                            .background(couleur(t, dans: moyennes).opacity(0.25),
                                        in: RoundedRectangle(cornerRadius: 12))
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                Text("Source : NASA POWER (température à 2 m, moyennes annuelles)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Réchauffement")
        .task(id: lieu.latitude) {
            await vm.charger(latitude: lieu.latitude, longitude: lieu.longitude)
        }
    }
}

#Preview { RechauffementView().environment(LieuStore()).environment(FavorisStore()) }
