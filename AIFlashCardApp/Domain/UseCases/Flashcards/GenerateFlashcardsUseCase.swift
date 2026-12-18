//
//  GenerateFlashcardsUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

// WHY does this Use Case take both AIRepository AND FlashcardRepository?
// Generating flashcards is a two-step business operation:
// 1. Ask AI to create them (AIRepository)
// 2. Persist them locally (FlashcardRepository)
// Both steps are part of one business transaction. The Use Case
// coordinates them. The ViewModel just awaits the result.

import Foundation

final class GenerateFlashcardsUseCase: Sendable {
    private let aiRepository: any AIRepository
    private let flashcardRepository: any FlashcardRepository

    init(aiRepository: any AIRepository, flashcardRepository: any FlashcardRepository) {
        self.aiRepository = aiRepository
        self.flashcardRepository = flashcardRepository
    }

    func execute(
        text: String,
        subject: String,
        chapterId: String,
        subjectId: String,
        count: Int = 10
    ) async throws -> [Flashcard] {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppError.unknown("Notes cannot be empty.")
        }
        guard text.count <= 8000 else {
            throw AppError.promptTooLong
        }

        // AI generates cards without knowing context IDs
        var flashcards = try await aiRepository.generateFlashcards(
            from: text,
            subject: subject,
            count: count
        )

        // Use Case stamps the correct context — this is business logic
        // WHY here and not in AIRepositoryImpl?
        // The repository doesn't know which chapter or subject the
        // user is working in. That context belongs to the Use Case.
        flashcards = flashcards.map { card in
            var stamped = card
            stamped = Flashcard(
                id: card.id,
                subjectId: subjectId,
                chapterId: chapterId,
                front: card.front,
                back: card.back,
                confidenceLevel: .unseen,
                reviewCount: 0,
                lastReviewedAt: nil,
                nextReviewAt: nil,
                createdAt: card.createdAt,
                updatedAt: card.updatedAt
            )
            return stamped
        }

        try await flashcardRepository.saveFlashcards(flashcards)
        return flashcards
    }
}
