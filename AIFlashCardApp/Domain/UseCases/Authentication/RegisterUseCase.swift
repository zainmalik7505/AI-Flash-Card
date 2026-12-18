//
//  RegisterUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class RegisterUseCase: Sendable {
    private let authRepository: any AuthRepository

    init(authRepository: any AuthRepository) {
        self.authRepository = authRepository
    }

    func execute(email: String, password: String, confirmPassword: String, name: String) async throws -> User {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName  = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else { throw AppError.invalidCredentials }
        guard trimmedEmail.contains("@") else { throw AppError.invalidCredentials }
        guard password.count >= 8 else { throw AppError.weakPassword }
        guard password == confirmPassword else { throw AppError.invalidCredentials }

        return try await authRepository.register(email: trimmedEmail, password: password, name: trimmedName)
    }
}
