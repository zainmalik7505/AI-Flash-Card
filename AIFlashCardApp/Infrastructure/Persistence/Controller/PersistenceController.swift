//
//  PersistenceController.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import SwiftData

// WHY a PersistenceController instead of putting ModelContainer in the App?
// SwiftUI's .modelContainer modifier is convenient but injects the
// container into the environment — coupling your architecture to
// the view hierarchy. A dedicated controller lets any layer
// (including background tasks and tests) access the container
// without needing a View.

final class PersistenceController {

    static let shared = PersistenceController()

    static func makePreview() -> PersistenceController {
        PersistenceController(inMemory: true)
    }

    let container: ModelContainer

    init(inMemory: Bool = false) {
        let schema = Schema([
            FlashcardEntity.self,
            SubjectEntity.self,
            ChapterEntity.self,
            QuizEntity.self,
            StudySessionEntity.self,
            QuizAttemptEntity.self

        ])

        let config = ModelConfiguration(
            "AIFlashcardStore",        // WHY a named store?
                                       // Unnamed stores get a random path each time
                                       // in some Xcode/simulator combos, causing
                                       // the app to create a new DB on every launch.
                                       // A fixed name pins it to a stable file path.
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            allowsSave: true,
            cloudKitDatabase: .none
        )

        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("SwiftData container failed: \(error)")
        }
    }

    var mainContext: ModelContext {
        container.mainContext
    }

    func makeBackgroundContext() -> ModelContext {
        ModelContext(container)
    }
}
