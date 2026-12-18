//
//  ChapterEntity.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation
import SwiftData

@Model
final class ChapterEntity {
    @Attribute(.unique) var id: String
    var subjectId: String
    var title: String
    var orderIndex: Int
    var flashcardCount: Int
    var createdAt: Date
    var updatedAt: Date
    var isSynced: Bool

    init(
        id: String,
        subjectId: String,
        title: String,
        orderIndex: Int = 0,
        flashcardCount: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isSynced: Bool = false
    ) {
        self.id = id
        self.subjectId = subjectId
        self.title = title
        self.orderIndex = orderIndex
        self.flashcardCount = flashcardCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isSynced = isSynced
    }

    func toDomain() -> Chapter {
        Chapter(
            id: id,
            subjectId: subjectId,
            title: title,
            orderIndex: orderIndex,
            flashcardCount: flashcardCount,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    static func fromDomain(_ domain: Chapter) -> ChapterEntity {
        ChapterEntity(
            id: domain.id,
            subjectId: domain.subjectId,
            title: domain.title,
            orderIndex: domain.orderIndex,
            flashcardCount: domain.flashcardCount,
            createdAt: domain.createdAt,
            updatedAt: domain.updatedAt
        )
    }
}
