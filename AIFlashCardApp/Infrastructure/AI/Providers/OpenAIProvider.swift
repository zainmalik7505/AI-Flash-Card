//
//  OpenAIProvider.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class OpenAIProvider: AIProvider {

    private let apiKey: String
    private let session: URLSession

    init(apiKey: String? = nil, session: URLSession = .shared) {
        self.apiKey = apiKey ?? APIKeys.openAI
        self.session = session
    }

    func generate(prompt: String, systemInstruction: String) async throws -> String {
        // OpenAI API call here
        // AIRepositoryImpl.generateFlashcards() doesn't change at all
        // Only this file changes when swapping providers
        fatalError("OpenAIProvider not yet implemented")
    }
}
