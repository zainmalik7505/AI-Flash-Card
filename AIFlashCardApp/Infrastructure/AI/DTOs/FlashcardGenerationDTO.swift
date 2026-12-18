//
//  FlashcardGenerationDTO.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation

// WHY a separate DTO for the AI's flashcard output?
// Gemini returns JSON that matches THIS shape — not your domain Flashcard.
// Parsing into this DTO first, then mapping to domain, means a change
// in Gemini's output format only requires changing this DTO and the
// mapping function — not the domain entity.

struct FlashcardGenerationDTO: Decodable {
    let flashcards: [FlashcardDTO]

    struct FlashcardDTO: Decodable {
        let front: String
        let back: String
    }
}

struct QuizGenerationDTO: Decodable {
    let title: String
    let questions: [QuestionDTO]

    struct QuestionDTO: Decodable {
        let text: String
        let options: [String]
        let correctAnswer: String
        let explanation: String?
    }
}
