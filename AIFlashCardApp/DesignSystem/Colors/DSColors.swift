//
//  DSColors.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

// DesignSystem/Colors/DSColors.swift

import SwiftUI

enum DSColors {
    static let primary        = Color("Primary", bundle: nil)
    static let primaryLight   = Color("PrimaryLight", bundle: nil)
    static let secondary      = Color("Secondary", bundle: nil)
    static let background     = Color(uiColor: .systemBackground)
    static let surfaceCard    = Color(uiColor: .secondarySystemBackground)
    static let textPrimary    = Color(uiColor: .label)
    static let textSecondary  = Color(uiColor: .secondaryLabel)
    static let error          = Color(uiColor: .systemRed)
    static let success        = Color(uiColor: .systemGreen)
    static let warning        = Color(uiColor: .systemOrange)
    static let divider        = Color(uiColor: .separator)
}

// Add to Assets.xcassets:
// "Primary"      → #4F46E5  (indigo)   dark: #818CF8
// "PrimaryLight" → #EEF2FF             dark: #1E1B4B
// "Secondary"    → #0EA5E9  (sky blue) dark: #38BDF8
