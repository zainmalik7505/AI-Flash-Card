//
//  Quiz.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

struct Quiz: Identifiable, Equatable, Sendable {
    let id: String
    let subjectId: String
    let chapterId: String?        // nil = quiz spans entire subject
    var title: String
    var questions: [Question]
    var attempts: [QuizAttempt]
    let createdAt: Date

    var questionCount: Int { questions.count }

    var bestScore: Double? {
        attempts.map(\.scorePercentage).max()
    }
}

struct QuizAttempt: Identifiable, Equatable, Sendable {
    let id: String
    let quizId: String
    var answers: [String: String]  // questionId → chosen answer
    var scorePercentage: Double
    var completedAt: Date
}
