//
//  DSLoadingView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import SwiftUI

struct DSLoadingView: View {
    var message: String = "Loading..."

    var body: some View {
        VStack(spacing: DSSpacing.md) {
            ProgressView()
                .scaleEffect(1.2)
            Text(message)
                .font(DSTypography.callout)
                .foregroundStyle(DSColors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
