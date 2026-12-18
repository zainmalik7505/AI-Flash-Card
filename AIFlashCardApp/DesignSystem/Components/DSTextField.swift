//
//  DSTextField.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import SwiftUI

struct DSTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var errorMessage: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(title)
                .font(DSTypography.caption.weight(.medium))
                .foregroundStyle(DSColors.textSecondary)

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(
                            keyboardType == .emailAddress ? .never : .sentences
                        )
                }
            }
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, DSSpacing.sm)
            .background(DSColors.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        errorMessage != nil ? DSColors.error : DSColors.divider,
                        lineWidth: 1
                    )
            )

            if let message = errorMessage {
                Text(message)
                    .font(DSTypography.caption)
                    .foregroundStyle(DSColors.error)
            }
        }
    }
}
