//
//  SettingsView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 10/06/2026.
//


import SwiftUI

struct SettingsView: View {
    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    Button(role: .destructive) {
                        Task {
                            try? await container.logoutUseCase.execute()
                        }
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
