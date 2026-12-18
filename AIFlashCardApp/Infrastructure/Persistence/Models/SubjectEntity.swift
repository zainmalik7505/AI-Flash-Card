//
//  SubjectEntity.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import SwiftData

@Model
final class SubjectEntity {
    @Attribute(.unique) var id: String
    var name: String
    var colorHex: String
    var iconName: String
    var createdAt: Date
    var updatedAt: Date
    var isSynced: Bool

    // WHY not a relationship to ChapterEntity?
    // SwiftData relationships are powerful but add cascade complexity.
    // For now, chapters store their subjectId as a String.
    // We query chapters by subjectId when needed.
    // Add @Relationship later once you're comfortable with the basics.

    init(
        id: String,
        name: String,
        colorHex: String,
        iconName: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isSynced: Bool = false
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.iconName = iconName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isSynced = isSynced
    }

    func toDomain(chapters: [Chapter] = []) -> Subject {
        Subject(
            id: id,
            name: name,
            colorHex: colorHex,
            iconName: iconName,
            chapters: chapters,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    static func fromDomain(_ domain: Subject) -> SubjectEntity {
        SubjectEntity(
            id: domain.id,
            name: domain.name,
            colorHex: domain.colorHex,
            iconName: domain.iconName,
            createdAt: domain.createdAt,
            updatedAt: domain.updatedAt
        )
    }
}
