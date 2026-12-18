//
//  SubmitQuizUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

final class SubmitQuizUseCase: Sendable {
    private let quizRepository: any QuizRepository

    init(quizRepository: any QuizRepository) {
        self.quizRepository = quizRepository
    }

    func execute(attempt: QuizAttempt, quizId: String) async throws {
        try await quizRepository.saveAttempt(attempt, for: quizId)
    }
    
}
