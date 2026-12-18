//
//  FlashcardAssembly.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

class FlashcardAssembly {

    // WHY inject PersistenceController instead of using .shared?
    // Tests pass in PersistenceController.makePreview() (in-memory).
    // The assembly doesn't need to know which one it gets.
    private let persistence: PersistenceController
    
    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    // WHY lazy here?
    // SwiftDataFlashcardRepository needs a ModelContext, which is
    // expensive to set up. Lazy means it's only created when first
    // needed, not at app launch.
    private lazy var _flashcardRepository: any FlashcardRepository = {
        SwiftDataFlashcardRepository()
    }()

    // WHY a singleton AIRepository?
    // It holds the URLSession configuration and API key reference.
    // Recreating it per use case would be wasteful.
    private lazy var _aiRepository: any AIRepository = {
        // GeminiProvider is the concrete implementation.
        // To switch to OpenAI: return AIRepositoryImpl(provider: OpenAIProvider())
        let provider = OpenRouterProvider()
        return AIRepositoryImpl(provider: provider)
    }()

    func makeFlashcardRepository() -> any FlashcardRepository {
        _flashcardRepository
    }

    func makeAIRepository() -> any AIRepository {
        _aiRepository
    }

    func makeGenerateFlashcardsUseCase(
        aiRepository: any AIRepository,
        flashcardRepository: any FlashcardRepository
    ) -> GenerateFlashcardsUseCase {
        GenerateFlashcardsUseCase(
            aiRepository: aiRepository,
            flashcardRepository: flashcardRepository
        )
    }

    func makeGetFlashcardsUseCase(
        flashcardRepository: any FlashcardRepository
    ) -> GetFlashcardsUseCase {
        GetFlashcardsUseCase(flashcardRepository: flashcardRepository)
    }

    func makeSaveFlashcardsUseCase(
        flashcardRepository: any FlashcardRepository
    ) -> SaveFlashcardsUseCase {
        SaveFlashcardsUseCase(flashcardRepository: flashcardRepository)
    }
}
