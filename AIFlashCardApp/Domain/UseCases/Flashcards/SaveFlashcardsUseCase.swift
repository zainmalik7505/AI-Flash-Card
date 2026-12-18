//
//  SaveFlashcardsUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class SaveFlashcardsUseCase: Sendable {
    private let flashcardRepository: any FlashcardRepository

    init(flashcardRepository: any FlashcardRepository) {
        self.flashcardRepository = flashcardRepository
    }

    func execute(_ flashcards: [Flashcard]) async throws {
        guard !flashcards.isEmpty else { return }
        try await flashcardRepository.saveFlashcards(flashcards)
    }

    // Called after each card review in study mode
    func executeReview(_ flashcard: Flashcard, confidence: ConfidenceLevel) async throws -> Flashcard {
        var updated = flashcard
        updated.confidenceLevel = confidence
        updated.reviewCount += 1
        updated.lastReviewedAt = Date()
        updated.nextReviewAt = Date().addingTimeInterval(confidence.nextReviewInterval)
        updated.updatedAt = Date()

        try await flashcardRepository.updateFlashcard(updated)
        return updated
    }
}
