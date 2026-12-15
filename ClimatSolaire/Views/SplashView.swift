//
//  SplashView.swift
//  ClimatSolaire
//
//  Created by tplocal on 15/12/2026.
//

import SwiftUI

struct SplashView: View {
    @State private var tourne = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 90))
                    .foregroundStyle(.orange)
                    .rotationEffect(.degrees(tourne ? 360 : 0))
                    .scaleEffect(pulse ? 1.1 : 0.95)
                Text("Climat et énergie solaire")
                    .font(.title2.bold())
                Text("Données NASA POWER et FIRMS")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) { tourne = true }
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

#Preview { SplashView() }
