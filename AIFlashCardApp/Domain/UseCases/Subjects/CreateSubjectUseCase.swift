//
//  CreateSubjectUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class CreateSubjectUseCase: Sendable {
    private let subjectRepository: any SubjectRepository

    init(subjectRepository: any SubjectRepository) {
        self.subjectRepository = subjectRepository
    }

    func execute(name: String, colorHex: String, iconName: String) async throws -> Subject {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw AppError.unknown("Subject name cannot be empty.") }

        let subject = Subject(
            id: UUID().uuidString,
            name: trimmed,
            colorHex: colorHex,
            iconName: iconName,
            chapters: [],
            createdAt: Date(),
            updatedAt: Date()
        )

        return try await subjectRepository.createSubject(subject)
    }
}
