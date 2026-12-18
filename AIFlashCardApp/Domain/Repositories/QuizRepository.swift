//
//  QuizRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

protocol QuizRepository: Sendable {
    func saveQuiz(_ quiz: Quiz) async throws -> Quiz
    func getQuizzes(for subjectId: String) async throws -> [Quiz]
    func saveAttempt(_ attempt: QuizAttempt, for quizId: String) async throws
}
