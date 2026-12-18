//
//  AIFlashCardAppApp.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import SwiftUI
import SwiftData

@main
struct AIFlashCardAppApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        FirebaseAuthService.configure()
    }

    private let container = AppContainer.shared

    var body: some Scene {
        WindowGroup {
            RootView(container: container)  
        }
        .modelContainer(sharedModelContainer)
    }
    
    
}
