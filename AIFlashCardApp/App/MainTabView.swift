//
//  MainTabView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct MainTabView: View {
    private let container: AppContainer
    @State private var router = AppRouter()

    init(container: AppContainer) {
        self.container = container
    }

    var body: some View {
        TabView {
            NavigationStack(path: $router.path) {
                RouterView(router: router, container: container)
            }
            .environment(router)          // ← moved here, covers sheets/fullscreen too
            .tabItem {
                Label("Subjects", systemImage: "books.vertical.fill")
            }

            Text("Quiz")
                .tabItem { Label("Quiz", systemImage: "checkmark.square.fill") }

            Text("Progress")
                .tabItem { Label("Progress", systemImage: "chart.bar.fill") }

            SettingsView(container: container)
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(DSColors.primary)
    }
}
