//
//  AuthenticationViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY one ViewModel for both Login and Register?
// They share state (email, password, isLoading, error) and
// the same lifecycle. Two ViewModels would duplicate that.
// The active screen just binds to the relevant properties.

@Observable
final class AuthenticationViewModel {

    // MARK: - Input state (bound to form fields)
    var email = ""
    var password = ""
    var confirmPassword = ""
    var displayName = ""

    // MARK: - UI state
    var isLoading = false
    var error: AppError?
    var showError = false

    // MARK: - Use Cases (injected, never created here)
    private let loginUseCase: LoginUseCase
    private let registerUseCase: RegisterUseCase
    private let logoutUseCase: LogoutUseCase

    init(
        loginUseCase: LoginUseCase,
        registerUseCase: RegisterUseCase,
        logoutUseCase: LogoutUseCase
    ) {
        self.loginUseCase = loginUseCase
        self.registerUseCase = registerUseCase
        self.logoutUseCase = logoutUseCase
    }

    // MARK: - Validation (presentation-level, not business logic)
    // WHY validate here AND in the use case?
    // The use case validates for correctness (business rules).
    // The ViewModel validates for UI feedback — disabling the
    // button before the user even taps it. Two different concerns.
    var isLoginFormValid: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        password.count >= 8
    }

    var isRegisterFormValid: Bool {
        isLoginFormValid &&
        !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        password == confirmPassword
    }

    // MARK: - Actions
    func login() async {
        guard isLoginFormValid else { return }
        await perform {
            try await self.loginUseCase.execute(
                email: self.email,
                password: self.password
            )
        }
    }

    func register() async {
        guard isRegisterFormValid else { return }
        await perform {
            try await self.registerUseCase.execute(
                email: self.email,
                password: self.password,
                confirmPassword: self.confirmPassword,
                name: self.displayName
            )
        }
    }

    func logout() async {
        await perform {
            try await self.logoutUseCase.execute()
        }
    }

    // WHY a private perform helper?
    // Every action needs: set isLoading, try, catch, clear isLoading.
    // Without this helper that's 8 lines per action. With it: 3.
    // DRY at the ViewModel level.
    private func perform(_ action: () async throws -> Void) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            try await action()
        } catch let appError as AppError {
            error = appError
            showError = true
        } catch {
            self.error = .unknown(error.localizedDescription)
            showError = true
        }
    }

    // MARK: - Helpers
    func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
        displayName = ""
        error = nil
    }
}
