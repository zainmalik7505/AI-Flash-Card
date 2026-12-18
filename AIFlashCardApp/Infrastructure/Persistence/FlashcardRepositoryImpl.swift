//
//  FlashcardRepositoryImpl.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import SwiftData

// This class is the concrete implementation of FlashcardRepository.
// The domain layer never sees this type — it only knows the protocol.

final class SwiftDataFlashcardRepository: FlashcardRepository {

    private let persistence: PersistenceController

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    // MARK: - Fetch

    func getFlashcards(for chapterId: String) async throws -> [Flashcard] {
        let context = persistence.mainContext
        let predicate = #Predicate<FlashcardEntity> { $0.chapterId == chapterId }
        let descriptor = FetchDescriptor<FlashcardEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.createdAt)]
        )

        do {
            let entities = try context.fetch(descriptor)
            return entities.map { $0.toDomain() }
        } catch {
            throw AppError.fetchFailed(error.localizedDescription)
        }
    }

    func getDueFlashcards(for subjectId: String) async throws -> [Flashcard] {
        let context = persistence.mainContext
        let now = Date()
        let predicate = #Predicate<FlashcardEntity> {
            $0.subjectId == subjectId &&
            ($0.nextReviewAt == nil || $0.nextReviewAt! <= now)
        }
        let descriptor = FetchDescriptor<FlashcardEntity>(predicate: predicate)

        do {
            let entities = try context.fetch(descriptor)
            return entities.map { $0.toDomain() }
        } catch {
            throw AppError.fetchFailed(error.localizedDescription)
        }
    }

    // MARK: - Save

    func saveFlashcards(_ flashcards: [Flashcard]) async throws {
        // WHY background context for batch saves?
        // Saving 20 AI-generated cards on the main context
        // would stutter the UI. Background context runs off main thread.
        let context = persistence.makeBackgroundContext()

        do {
            for domain in flashcards {
                // Check for existing before inserting to avoid duplicates
                let id = domain.id
                let predicate = #Predicate<FlashcardEntity> { $0.id == id }
                let descriptor = FetchDescriptor<FlashcardEntity>(predicate: predicate)
                let existing = try context.fetch(descriptor).first

                if let existing {
                    existing.update(from: domain)
                } else {
                    let entity = FlashcardEntity.fromDomain(domain)
                    context.insert(entity)
                }
            }
            try context.save()
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    // MARK: - Update (single card — called after each study review)

    func updateFlashcard(_ flashcard: Flashcard) async throws {
        let context = persistence.mainContext
        let id = flashcard.id
        let predicate = #Predicate<FlashcardEntity> { $0.id == id }
        let descriptor = FetchDescriptor<FlashcardEntity>(predicate: predicate)

        do {
            guard let entity = try context.fetch(descriptor).first else {
                throw AppError.notFound
            }
            entity.update(from: flashcard)
            try context.save()
        } catch let appError as AppError {
            throw appError
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    // MARK: - Delete

    func deleteFlashcard(id: String) async throws {
        let context = persistence.mainContext
        let predicate = #Predicate<FlashcardEntity> { $0.id == id }
        let descriptor = FetchDescriptor<FlashcardEntity>(predicate: predicate)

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

    // MARK: - Study sessions

    func saveStudySession(_ session: StudySession) async throws {
        let context = persistence.mainContext
        let entity = StudySessionEntity.fromDomain(session)
        context.insert(entity)

        do {
            try context.save()
        } catch {
            throw AppError.saveFailed(error.localizedDescription)
        }
    }

    func getStudySessions(for userId: String) async throws -> [StudySession] {
        let context = persistence.mainContext
        let predicate = #Predicate<StudySessionEntity> { $0.userId == userId }
        let descriptor = FetchDescriptor<StudySessionEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )

        do {
            let entities = try context.fetch(descriptor)
            return entities.map { $0.toDomain() }
        } catch {
            throw AppError.fetchFailed(error.localizedDescription)
        }
    }
}
