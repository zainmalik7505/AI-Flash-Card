//
//  QuizAttemptEntity.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation
import SwiftData

@Model
final class QuizAttemptEntity {
    @Attribute(.unique) var id: String
    var quizId: String
    var answersData: Data        // [questionId: selectedAnswer] as JSON
    var scorePercentage: Double
    var completedAt: Date

    init(
        id: String,
        quizId: String,
        answersData: Data = Data(),
        scorePercentage: Double,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.quizId = quizId
        self.answersData = answersData
        self.scorePercentage = scorePercentage
        self.completedAt = completedAt
    }
}
