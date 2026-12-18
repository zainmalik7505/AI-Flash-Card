//
//  AuthenticationAssembly.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY one Assembly per feature?
// Each assembly knows how to build one slice of the graph.
// AuthenticationAssembly knows Firebase auth details.
// FlashcardAssembly knows SwiftData + Gemini details.
// They never need to know about each other.
//
// For unit tests: subclass or replace the assembly with a mock version
// that returns MockAuthRepository instead of FirebaseAuthRepository.

class AuthenticationAssembly {

    // Singleton repository — Firebase connection is expensive to recreate
    private lazy var _authRepository: any AuthRepository = {
        FirebaseAuthRepository()
    }()

    func makeAuthRepository() -> any AuthRepository {
        _authRepository
    }

    func makeLoginUseCase(authRepository: any AuthRepository) -> LoginUseCase {
        LoginUseCase(authRepository: authRepository)
    }

    func makeRegisterUseCase(authRepository: any AuthRepository) -> RegisterUseCase {
        RegisterUseCase(authRepository: authRepository)
    }

    func makeLogoutUseCase(authRepository: any AuthRepository) -> LogoutUseCase {
        LogoutUseCase(authRepository: authRepository)
    }
}
