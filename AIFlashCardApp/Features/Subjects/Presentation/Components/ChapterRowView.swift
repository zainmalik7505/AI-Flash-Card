//
//  ChapterRowView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import SwiftUI

struct ChapterRowView: View {
    let chapter: Chapter

    var body: some View {
        DSCard {
            HStack(spacing: DSSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(DSColors.primaryLight)
                        .frame(width: 40, height: 40)
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(DSColors.primary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(chapter.title)
                        .font(DSTypography.headline)
                        .foregroundStyle(DSColors.textPrimary)
                    Text("\(chapter.flashcardCount) cards")
                        .font(DSTypography.caption)
                        .foregroundStyle(DSColors.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(DSColors.textSecondary)
            }
        }
    }
}
