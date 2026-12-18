//
//  GetSubjectsUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class GetSubjectsUseCase: Sendable {
    private let subjectRepository: any SubjectRepository

    init(subjectRepository: any SubjectRepository) {
        self.subjectRepository = subjectRepository
    }

    func execute(userId: String) async throws -> [Subject] {
        let subjects = try await subjectRepository.getSubjects(for: userId)
        // Business rule: always return sorted by name
        return subjects.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
