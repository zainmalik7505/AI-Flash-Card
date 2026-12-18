//
//  FlashcardRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

protocol FlashcardRepository: Sendable {
    func getFlashcards(for chapterId: String) async throws -> [Flashcard]
    func getDueFlashcards(for subjectId: String) async throws -> [Flashcard]
    func saveFlashcards(_ flashcards: [Flashcard]) async throws
    func updateFlashcard(_ flashcard: Flashcard) async throws
    func deleteFlashcard(id: String) async throws
    func saveStudySession(_ session: StudySession) async throws
    func getStudySessions(for userId: String) async throws -> [StudySession]
}
