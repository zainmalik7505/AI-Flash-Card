//
//  FirebaseAuthService.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation
import FirebaseCore

// WHY a separate FirebaseAuthService for configuration?
// Firebase setup (FirebaseApp.configure()) must happen exactly once
// at app launch. Keeping it isolated means the repository doesn't
// need to know when or how Firebase was initialized.

enum FirebaseAuthService {
    static func configure() {
        FirebaseApp.configure()
    }
}
