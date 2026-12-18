//
//  FirebaseAuthRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation
import FirebaseAuth

// WHY does this class exist in Infrastructure and not Domain?
// It imports FirebaseAuth — a third-party framework.
// Domain must stay framework-free. This class is the adapter
// that translates Firebase's types into your domain types.
// If Firebase changes its API, only this file needs updating.

final class FirebaseAuthRepository: AuthRepository {

    private let auth = Auth.auth()

    // MARK: - Login
    func login(email: String, password: String) async throws -> User {
        do {
            let result = try await auth.signIn(withEmail: email, password: password)
            return mapToDomain(result.user)
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Register
    func register(email: String, password: String, name: String) async throws -> User {
        do {
            let result = try await auth.createUser(withEmail: email, password: password)

            // Set display name immediately after creation
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = name
            try await changeRequest.commitChanges()

            return mapToDomain(result.user)
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Logout
    func logout() async throws {
        do {
            try auth.signOut()
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }

    // MARK: - Current user
    func currentUser() -> User? {
        auth.currentUser.map { mapToDomain($0) }
    }

    // MARK: - Auth state stream
    // WHY AsyncStream instead of a Combine publisher?
    // AsyncStream works natively with Swift Concurrency and
    // doesn't require Combine imports in the domain layer.
    // The ViewModel uses `for await` — clean and readable.
    func authStateStream() -> AsyncStream<User?> {
        AsyncStream { continuation in
            let handle = Auth.auth().addStateDidChangeListener { _, firebaseUser in
                let user = firebaseUser.map { self.mapToDomain($0) }
                continuation.yield(user)
            }
            continuation.onTermination = { _ in
                Auth.auth().removeStateDidChangeListener(handle)
            }
        }
    }

    // MARK: - Mapping

    // WHY a private mapping function?
    // FIRUser → User translation is an Infrastructure detail.
    // It never leaks into the domain or presentation layers.
    private func mapToDomain(_ firebaseUser: FirebaseAuth.User) -> User {
        User(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? "",
            displayName: firebaseUser.displayName,
            createdAt: firebaseUser.metadata.creationDate ?? Date()
        )
    }

    // WHY map Firebase error codes manually?
    // Firebase throws NSError with domain-specific codes.
    // If you let those bubble up, your ViewModels import
    // FirebaseAuth just to switch on error codes — breaking
    // the dependency rule. Mapping here keeps that coupling contained.
    private func mapFirebaseError(_ error: NSError) -> AppError {
        let code = AuthErrorCode(rawValue: error.code)
        switch code {
        case .wrongPassword, .invalidEmail, .invalidCredential:
            return .invalidCredentials
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .networkError:
            return .networkUnavailable
        case .userNotFound:
            return .invalidCredentials
        default:
            return .unknown(error.localizedDescription)
        }
    }
}
