//
//  OpenRouterResponseDTO.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import Foundation

struct OpenRouterResponseDTO: Decodable {
    let choices: [Choice]

    struct Choice: Decodable {
        let message: Message
    }

    struct Message: Decodable {
        let content: String
    }

    var firstContent: String? {
        choices.first?.message.content
    }
}
