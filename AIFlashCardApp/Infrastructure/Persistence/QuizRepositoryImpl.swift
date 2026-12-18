//
//  QuizRepositoryImpl.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import SwiftData

final class SwiftDataQuizRepository: QuizRepository {

    private let persistence: PersistenceController

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    func saveQuiz(_ quiz: Quiz) async throws -> Quiz {
        let context = persistence.mainContext

        do {
            let entity = try QuizEntity.fromDomain(quiz)
            context.insert(entity)
            try context.save()
            return quiz
        } catch let appError as AppError {
            throw appError
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    func getQuizzes(for subjectId: String) async throws -> [Quiz] {
        let context = persistence.mainContext
        let predicate = #Predicate<QuizEntity> { $0.subjectId == subjectId }
        let descriptor = FetchDescriptor<QuizEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        do {
            let entities = try context.fetch(descriptor)
            return entities.map { $0.toDomain() }
        } catch {
            throw AppError.fetchFailed(error.localizedDescription)
        }
    }

    func saveAttempt(_ attempt: QuizAttempt, for quizId: String) async throws {
        let context = persistence.mainContext

        let answersData = (try? JSONEncoder().encode(attempt.answers)) ?? Data()

        let entity = QuizAttemptEntity(
            id: attempt.id,
            quizId: quizId,
            answersData: answersData,
            scorePercentage: attempt.scorePercentage,
            completedAt: attempt.completedAt
        )

        context.insert(entity)

        do {
            try context.save()
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }
}
