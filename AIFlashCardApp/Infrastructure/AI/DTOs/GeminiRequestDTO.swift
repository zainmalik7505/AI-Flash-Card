//
//  GeminiRequestDTO.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation

struct GeminiRequestDTO: Encodable {
    let contents: [GeminiContent]
    let systemInstruction: GeminiSystemInstruction?
    let generationConfig: GeminiGenerationConfig

    struct GeminiContent: Encodable {
        let role: String            // "user"
        let parts: [GeminiPart]
    }

    struct GeminiPart: Encodable {
        let text: String
    }

    struct GeminiSystemInstruction: Encodable {
        let parts: [GeminiPart]
    }

    struct GeminiGenerationConfig: Encodable {
        let temperature: Double
        let maxOutputTokens: Int
        let responseMimeType: String  // "application/json" forces JSON output
    }
}
