//
//  Chapter.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

struct Chapter: Identifiable, Equatable, Sendable, Hashable {
    let id: String
    let subjectId: String         // parent reference — not a nested object
    var title: String
    var orderIndex: Int           // for manual reordering
    var flashcardCount: Int       // denormalized for performance
    let createdAt: Date
    var updatedAt: Date
}
