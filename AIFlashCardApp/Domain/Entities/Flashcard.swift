//
//  Flashcard.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY a confidence level enum instead of a raw Int?
// Spaced repetition needs semantic meaning: "hard", "medium", "easy"
// map to review intervals. An Int leaks that business rule into
// every place that reads the flashcard. The enum owns the rule.

struct Flashcard: Identifiable, Equatable, Sendable, Codable {
    let id: String
    let subjectId: String
    let chapterId: String
    var front: String             // question / term
    var back: String              // answer / definition
    var confidenceLevel: ConfidenceLevel
    var reviewCount: Int
    var lastReviewedAt: Date?
    var nextReviewAt: Date?       // computed by spaced repetition logic
    let createdAt: Date
    var updatedAt: Date

    // WHY isOverdue here instead of in the ViewModel?
    // This is business logic: "is this card due for review?"
    // It belongs to the entity, not the UI layer. The ViewModel
    // just reads this property.
    var isOverdue: Bool {
        guard let nextReview = nextReviewAt else { return true }
        return nextReview <= Date()
    }
}

enum ConfidenceLevel: Int, Codable, CaseIterable, Sendable {
    case unseen   = 0
    case hard     = 1
    case medium   = 2
    case easy     = 3

    // WHY nextReviewInterval on the enum?
    // Spaced repetition intervals are a domain rule. They belong
    // in the domain layer, not in a ViewModel or service.
    var nextReviewInterval: TimeInterval {
        switch self {
        case .unseen:  return 0
        case .hard:    return 60 * 60 * 4        // 4 hours
        case .medium:  return 60 * 60 * 24       // 1 day
        case .easy:    return 60 * 60 * 24 * 4   // 4 days
        }
    }

    var label: String {
        switch self {
        case .unseen:  return "New"
        case .hard:    return "Hard"
        case .medium:  return "Medium"
        case .easy:    return "Easy"
        }
    }
}
