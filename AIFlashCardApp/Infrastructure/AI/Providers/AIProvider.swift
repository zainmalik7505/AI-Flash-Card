//
//  AIProvider.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY AIProvider as a protocol inside Infrastructure and not Domain?
// AIRepository is the domain boundary — that's the protocol Use Cases depend on.
// AIProvider is an Infrastructure-level abstraction — it describes
// what a raw AI API call looks like before any business logic is applied.
//
// The split gives you two swap points:
//   1. Swap the entire AI system (AIRepository protocol — domain boundary)
//   2. Swap just the API vendor (AIProvider — infrastructure boundary)
//
// AIRepositoryImpl holds the prompt engineering and response parsing.
// AIProvider just sends text and returns text.

protocol AIProvider: Sendable {
    func generate(prompt: String, systemInstruction: String) async throws -> String
}
