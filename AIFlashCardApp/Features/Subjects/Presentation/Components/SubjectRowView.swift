//
//  SubjectRowView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct SubjectRowView: View {
    let subject: Subject

    var body: some View {
        DSCard {
            HStack(spacing: DSSpacing.md) {
                // Color icon
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: subject.colorHex).opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: subject.iconName)
                        .font(.system(size: 22))
                        .foregroundStyle(Color(hex: subject.colorHex))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(subject.name)
                        .font(DSTypography.headline)
                        .foregroundStyle(DSColors.textPrimary)
                    Text("\(subject.chapters.count) chapters · \(subject.flashcardCount) cards")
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
