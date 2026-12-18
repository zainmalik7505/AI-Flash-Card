//
//  GenerateQuizUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


final class GenerateQuizUseCase: Sendable {
    private let aiRepository: any AIRepository
    private let quizRepository: any QuizRepository

    init(aiRepository: any AIRepository, quizRepository: any QuizRepository) {
        self.aiRepository = aiRepository
        self.quizRepository = quizRepository
    }

    func execute(flashcards: [Flashcard], questionCount: Int = 5) async throws -> Quiz {
        guard flashcards.count >= 3 else {
            // Business rule: need at least 3 cards to make a meaningful quiz
            throw AppError.unknown("Need at least 3 flashcards to generate a quiz.")
        }

        var quiz = try await aiRepository.generateQuiz(
            from: flashcards,
            questionCount: min(questionCount, flashcards.count)
        )

        quiz = try await quizRepository.saveQuiz(quiz)
        return quiz
    }
}
