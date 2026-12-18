//
//  StudySession.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY a StudySession entity?
// It captures a single sitting of reviewing flashcards. Without it,
// you can't show "studied 12 cards yesterday" or track streaks.
// Progress tracking is a first-class domain concept.

struct StudySession: Identifiable, Equatable, Sendable {
    let id: String
    let userId: String
    let subjectId: String
    var cardsReviewed: Int
    var correctCount: Int
    var duration: TimeInterval     // seconds
    let startedAt: Date
    var endedAt: Date?

    var accuracy: Double {
        guard cardsReviewed > 0 else { return 0 }
        return Double(correctCount) / Double(cardsReviewed)
    }

    var isCompleted: Bool { endedAt != nil }
}
