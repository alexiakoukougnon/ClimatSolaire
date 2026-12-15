//
//  Style.swift
//  ClimatSolaire
//
//  Created by tplocal on 15/12/2026.
//

import Foundation
import SwiftUI

extension View {
    // Carte arrondie colorée, réutilisée sur tous les écrans
    func carte(_ teinte: Color = .gray) -> some View {
        self
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(teinte.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
    }
}
