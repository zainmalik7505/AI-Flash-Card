//
//  GetFlashcardsUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class GetFlashcardsUseCase: Sendable {
    private let flashcardRepository: any FlashcardRepository

    init(flashcardRepository: any FlashcardRepository) {
        self.flashcardRepository = flashcardRepository
    }

    func execute(chapterId: String) async throws -> [Flashcard] {
        try await flashcardRepository.getFlashcards(for: chapterId)
    }

    func executeDue(subjectId: String) async throws -> [Flashcard] {
        let due = try await flashcardRepository.getDueFlashcards(for: subjectId)
        // Business rule: shuffle due cards so study order varies
        return due.shuffled()
    }
}
