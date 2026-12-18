//
//  User.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY a domain User entity separate from Firebase's User type?
// Firebase gives you FIRUser. If you use that directly in your
// ViewModels, every ViewModel imports FirebaseAuth. When you
// switch auth providers, every ViewModel breaks. This struct is
// what the domain layer knows about a user — pure Swift.

struct User: Equatable, Sendable {
    let id: String
    let email: String
    let displayName: String?
    let createdAt: Date

    // Convenience for UI
    var initials: String {
        displayName?
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
            .uppercased()
        ?? String(email.prefix(2)).uppercased()
    }
}
