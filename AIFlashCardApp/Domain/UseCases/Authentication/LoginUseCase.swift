//
//  LoginUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


// WHY a Use Case instead of calling the repository directly from ViewModel?
// The ViewModel would need to know: call repo, handle error mapping,
// decide what "logged in" means. That's business logic in the UI layer.
// The Use Case owns that orchestration. The ViewModel just calls execute()
// and reacts to success or failure.

import Foundation

final class LoginUseCase: Sendable {
    private let authRepository: any AuthRepository

    init(authRepository: any AuthRepository) {
        self.authRepository = authRepository
    }

    func execute(email: String, password: String) async throws -> User {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty else {
            throw AppError.invalidCredentials
        }
        guard !password.isEmpty else {
            throw AppError.invalidCredentials
        }
        // Business rule: email format validation lives here, not in the View
        guard trimmedEmail.contains("@") else {
            throw AppError.invalidCredentials
        }

        return try await authRepository.login(email: trimmedEmail, password: password)
    }
}
