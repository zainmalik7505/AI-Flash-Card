//
//  AIRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


// WHY AIRepository instead of calling GeminiProvider directly?
// Use Cases depend on AIRepository (a protocol).
// GeminiProvider implements it.
// Tomorrow you add ClaudeProvider — same protocol, no Use Case changes.
// The repository also handles retry logic and response parsing,
// keeping all of that out of Use Cases.

protocol AIRepository: Sendable {
    func generateFlashcards(from text: String, subject: String, count: Int) async throws -> [Flashcard]
    func generateQuiz(from flashcards: [Flashcard], questionCount: Int) async throws -> Quiz
    func improveFlashcard(_ flashcard: Flashcard) async throws -> Flashcard
}
