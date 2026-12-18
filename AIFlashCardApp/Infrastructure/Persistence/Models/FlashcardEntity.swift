//
//  FlashcardEntity.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation
import SwiftData

// WHY suffix "Entity"?
// To distinguish from the domain Flashcard struct.
// Both exist in the same target. Without the suffix,
// the compiler sees two types named Flashcard.

@Model
final class FlashcardEntity {
    @Attribute(.unique) var id: String
    var subjectId: String
    var chapterId: String
    var front: String
    var back: String
    var confidenceLevel: Int      // stored as Int, mapped to enum on read
    var reviewCount: Int
    var lastReviewedAt: Date?
    var nextReviewAt: Date?
    var createdAt: Date
    var updatedAt: Date
    var isSynced: Bool            // WHY? Track what needs pushing to Firestore

    init(
        id: String,
        subjectId: String,
        chapterId: String,
        front: String,
        back: String,
        confidenceLevel: Int = 0,
        reviewCount: Int = 0,
        lastReviewedAt: Date? = nil,
        nextReviewAt: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isSynced: Bool = false
    ) {
        self.id = id
        self.subjectId = subjectId
        self.chapterId = chapterId
        self.front = front
        self.back = back
        self.confidenceLevel = confidenceLevel
        self.reviewCount = reviewCount
        self.lastReviewedAt = lastReviewedAt
        self.nextReviewAt = nextReviewAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isSynced = isSynced
    }

    // MARK: - Domain mapping

    // WHY mappers on the entity and not in the repository?
    // The entity owns the knowledge of its own structure.
    // The repository just calls .toDomain() and .update(from:).
    // Keeps repository code clean and the mapping logic testable.

    func toDomain() -> Flashcard {
        Flashcard(
            id: id,
            subjectId: subjectId,
            chapterId: chapterId,
            front: front,
            back: back,
            confidenceLevel: ConfidenceLevel(rawValue: confidenceLevel) ?? .unseen,
            reviewCount: reviewCount,
            lastReviewedAt: lastReviewedAt,
            nextReviewAt: nextReviewAt,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    func update(from domain: Flashcard) {
        front = domain.front
        back = domain.back
        confidenceLevel = domain.confidenceLevel.rawValue
        reviewCount = domain.reviewCount
        lastReviewedAt = domain.lastReviewedAt
        nextReviewAt = domain.nextReviewAt
        updatedAt = domain.updatedAt
        isSynced = false           // any update marks as unsynced
    }

    static func fromDomain(_ domain: Flashcard) -> FlashcardEntity {
        FlashcardEntity(
            id: domain.id,
            subjectId: domain.subjectId,
            chapterId: domain.chapterId,
            front: domain.front,
            back: domain.back,
            confidenceLevel: domain.confidenceLevel.rawValue,
            reviewCount: domain.reviewCount,
            lastReviewedAt: domain.lastReviewedAt,
            nextReviewAt: domain.nextReviewAt,
            createdAt: domain.createdAt,
            updatedAt: domain.updatedAt,
            isSynced: false
        )
    }
}
