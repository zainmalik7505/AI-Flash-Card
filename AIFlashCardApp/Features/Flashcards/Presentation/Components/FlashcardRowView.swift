//
//  FlashcardRowView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct FlashcardRowView: View {
    let card: Flashcard

    var body: some View {
        DSCard {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                HStack {
                    Text(card.front)
                        .font(DSTypography.headline)
                        .foregroundStyle(DSColors.textPrimary)
                        .lineLimit(2)
                    Spacer()
                    confidenceBadge
                }
                Text(card.back)
                    .font(DSTypography.body)
                    .foregroundStyle(DSColors.textSecondary)
                    .lineLimit(3)
            }
        }
    }

    private var confidenceBadge: some View {
        Text(card.confidenceLevel.label)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(badgeColor.opacity(0.15))
            .foregroundStyle(badgeColor)
            .clipShape(Capsule())
    }

    private var badgeColor: Color {
        switch card.confidenceLevel {
        case .unseen:  return DSColors.textSecondary
        case .hard:    return DSColors.error
        case .medium:  return DSColors.warning
        case .easy:    return DSColors.success
        }
    }
}
