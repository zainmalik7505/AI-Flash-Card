//
//  AuthRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


// WHY protocols instead of concrete types?
// The Domain layer defines WHAT it needs ("give me a way to log in").
// The Infrastructure layer decides HOW ("using Firebase").
// This means you can swap Firebase for Supabase by writing a new
// conforming type — zero changes to Use Cases or ViewModels.

protocol AuthRepository: Sendable {
    func login(email: String, password: String) async throws -> User
    func register(email: String, password: String, name: String) async throws -> User
    func logout() async throws
    func currentUser() -> User?
    func authStateStream() -> AsyncStream<User?>
}
