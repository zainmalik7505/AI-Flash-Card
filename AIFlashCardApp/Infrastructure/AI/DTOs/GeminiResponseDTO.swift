//
//  GeminiResponseDTO.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation

struct GeminiResponseDTO: Decodable {
    let candidates: [Candidate]

    struct Candidate: Decodable {
        let content: Content
    }

    struct Content: Decodable {
        let parts: [Part]
    }

    struct Part: Decodable {
        let text: String
    }

    // Convenience: pull the first text out
    var firstText: String? {
        candidates.first?.content.parts.first?.text
    }
}
