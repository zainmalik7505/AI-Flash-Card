//
//  DSButton.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import SwiftUI

enum DSButtonStyle {
    case primary
    case secondary
    case destructive
    case ghost
}

struct DSButton: View {
    let title: String
    var style: DSButtonStyle = .primary
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                // Hide text when loading (keeps button same width)
                Text(title)
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                        .scaleEffect(0.85)
                }
            }
            .font(DSTypography.headline)
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DSSpacing.md)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .opacity(isDisabled ? 0.5 : 1)
        }
        .disabled(isDisabled || isLoading)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:     return DSColors.primary
        case .secondary:   return DSColors.primaryLight
        case .destructive: return DSColors.error
        case .ghost:       return .clear
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary:     return .white
        case .secondary:   return DSColors.primary
        case .destructive: return .white
        case .ghost:       return DSColors.primary
        }
    }
}
