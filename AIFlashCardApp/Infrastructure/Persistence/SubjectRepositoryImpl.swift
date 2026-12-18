//
//  SubjectRepositoryImpl.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import SwiftData

final class SwiftDataSubjectRepository: SubjectRepository {

    private let persistence: PersistenceController

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    func getSubjects(for userId: String) async throws -> [Subject] {
        let context = persistence.mainContext

        // WHY no userId predicate?
        // SubjectEntity doesn't store userId yet — it fetches all subjects.
        // userId filtering happens at the Firestore sync layer (Phase 10).
        // For now, all subjects belong to the logged-in user.
        let descriptor = FetchDescriptor<SubjectEntity>(
            sortBy: [SortDescriptor(\.name)]
        )

        do {
            let subjectEntities = try context.fetch(descriptor)

            return try subjectEntities.map { subjectEntity in
                let subjectId = subjectEntity.id
                let chapterPredicate = #Predicate<ChapterEntity> {
                    $0.subjectId == subjectId
                }
                let chapterDescriptor = FetchDescriptor<ChapterEntity>(
                    predicate: chapterPredicate,
                    sortBy: [SortDescriptor(\.orderIndex)]
                )
                let chapters = try context.fetch(chapterDescriptor).map { $0.toDomain() }
                return subjectEntity.toDomain(chapters: chapters)
            }
        } catch {
            throw AppError.fetchFailed(error.localizedDescription)
        }
    }
    
    func createSubject(_ subject: Subject) async throws -> Subject {
        let context = persistence.mainContext
        let entity = SubjectEntity.fromDomain(subject)
        context.insert(entity)

        do {
            try context.save()
            return subject
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    func updateSubject(_ subject: Subject) async throws -> Subject {
        let context = persistence.mainContext
        let id = subject.id
        let predicate = #Predicate<SubjectEntity> { $0.id == id }
        let descriptor = FetchDescriptor<SubjectEntity>(predicate: predicate)

        do {
            guard let entity = try context.fetch(descriptor).first else {
                throw AppError.notFound
            }
            entity.name = subject.name
            entity.colorHex = subject.colorHex
            entity.iconName = subject.iconName
            entity.updatedAt = Date()
            entity.isSynced = false
            try context.save()
            return subject
        } catch let appError as AppError {
            throw appError
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    func deleteSubject(id: String) async throws {
        let context = persistence.mainContext
        let predicate = #Predicate<SubjectEntity> { $0.id == id }
        let descriptor = FetchDescriptor<SubjectEntity>(predicate: predicate)

        do {
            guard let entity = try context.fetch(descriptor).first else {
                throw AppError.notFound
            }
            context.delete(entity)

            // Cascade delete chapters manually
            // WHY manually? We're not using @Relationship, so
            // SwiftData won't cascade automatically.
            let chapterPredicate = #Predicate<ChapterEntity> { $0.subjectId == id }
            let chapterDescriptor = FetchDescriptor<ChapterEntity>(predicate: chapterPredicate)
            let chapters = try context.fetch(chapterDescriptor)
            chapters.forEach { context.delete($0) }

            try context.save()
        } catch let appError as AppError {
            throw appError
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    func createChapter(_ chapter: Chapter, in subjectId: String) async throws -> Chapter {
        let context = persistence.mainContext
        let entity = ChapterEntity.fromDomain(chapter)
        context.insert(entity)

        do {
            try context.save()
            return chapter
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    func deleteChapter(id: String, from subjectId: String) async throws {
        let context = persistence.mainContext
        let predicate = #Predicate<ChapterEntity> { $0.id == id }
        let descriptor = FetchDescriptor<ChapterEntity>(predicate: predicate)

        do {
            guard let entity = try context.fetch(descriptor).first else {
                throw AppError.notFound
            }
            context.delete(entity)
            try context.save()
        } catch let appError as AppError {
            throw appError
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }
}
