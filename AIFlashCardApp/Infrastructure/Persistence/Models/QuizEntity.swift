//
//  QuizEntity.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation
import SwiftData

@Model
final class QuizEntity {
    @Attribute(.unique) var id: String
    var subjectId: String
    var chapterId: String?
    var title: String
    // WHY store as Data instead of a relationship?
    // Questions are value types with no independent identity.
    // Encoding them as JSON Data is simpler than managing
    // a @Relationship to a QuestionEntity for this use case.
    var questionsData: Data
    var createdAt: Date
    var isSynced: Bool

    init(
        id: String,
        subjectId: String,
        chapterId: String? = nil,
        title: String,
        questionsData: Data = Data(),
        createdAt: Date = Date(),
        isSynced: Bool = false
    ) {
        self.id = id
        self.subjectId = subjectId
        self.chapterId = chapterId
        self.title = title
        self.questionsData = questionsData
        self.createdAt = createdAt
        self.isSynced = isSynced
    }

    func toDomain() -> Quiz {
        let questions = (try? JSONDecoder().decode([Question].self, from: questionsData)) ?? []
        return Quiz(
            id: id,
            subjectId: subjectId,
            chapterId: chapterId,
            title: title,
            questions: questions,
            attempts: [],
            createdAt: createdAt
        )
    }

    static func fromDomain(_ domain: Quiz) throws -> QuizEntity {
        let questionsData = try JSONEncoder().encode(domain.questions)
        return QuizEntity(
            id: domain.id,
            subjectId: domain.subjectId,
            chapterId: domain.chapterId,
            title: domain.title,
            questionsData: questionsData,
            createdAt: domain.createdAt
        )
    }
}
