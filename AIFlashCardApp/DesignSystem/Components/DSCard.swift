//
//  DSCard.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import SwiftUI

struct DSCard<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(DSSpacing.md)
            .background(DSColors.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
