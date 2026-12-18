//
//  StudySessionEntity.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import SwiftData

@Model
final class StudySessionEntity {
    @Attribute(.unique) var id: String
    var userId: String
    var subjectId: String
    var cardsReviewed: Int
    var correctCount: Int
    var duration: TimeInterval
    var startedAt: Date
    var endedAt: Date?
    var isSynced: Bool

    init(
        id: String,
        userId: String,
        subjectId: String,
        cardsReviewed: Int = 0,
        correctCount: Int = 0,
        duration: TimeInterval = 0,
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        isSynced: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.subjectId = subjectId
        self.cardsReviewed = cardsReviewed
        self.correctCount = correctCount
        self.duration = duration
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.isSynced = isSynced
    }

    func toDomain() -> StudySession {
        StudySession(
            id: id,
            userId: userId,
            subjectId: subjectId,
            cardsReviewed: cardsReviewed,
            correctCount: correctCount,
            duration: duration,
            startedAt: startedAt,
            endedAt: endedAt
        )
    }

    static func fromDomain(_ domain: StudySession) -> StudySessionEntity {
        StudySessionEntity(
            id: domain.id,
            userId: domain.userId,
            subjectId: domain.subjectId,
            cardsReviewed: domain.cardsReviewed,
            correctCount: domain.correctCount,
            duration: domain.duration,
            startedAt: domain.startedAt,
            endedAt: domain.endedAt
        )
    }
}
