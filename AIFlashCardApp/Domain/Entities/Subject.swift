//
//  Subject.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY Subject as a separate entity from Flashcard?
// A subject is an organizational container (e.g. "Physics").
// Chapters live inside subjects. Flashcards live inside chapters.
// This hierarchy lets users organize content and filter study
// sessions. If you collapse them, filtering becomes impossible
// without querying all flashcards.

struct Subject: Identifiable, Equatable, Sendable, Hashable {
    let id: String
    var name: String
    var colorHex: String          // e.g. "#FF6B6B" — stored, not computed
    var iconName: String          // SF Symbol name
    var chapters: [Chapter]
    let createdAt: Date
    var updatedAt: Date

    var flashcardCount: Int {
        chapters.reduce(0) { $0 + $1.flashcardCount }
    }
}
