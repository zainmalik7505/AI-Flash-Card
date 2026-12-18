//
//  DeepSeekProvider.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation

final class DeepSeekProvider: AIProvider {

    private let apiKey: String
    private let session: URLSession
    private let baseURL = "https://api.deepseek.com/v1/chat/completions"

    init(apiKey: String? = nil, session: URLSession = .shared) {
        self.apiKey = apiKey ?? APIKeys.deepSeek
        self.session = session
    }

    func generate(prompt: String, systemInstruction: String) async throws -> String {

        guard let url = URL(string: baseURL) else {
            throw AppError.unknown("Invalid DeepSeek URL")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30

        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        // ✅ DeepSeek OpenAI-compatible body
        let body: [String: Any] = [
            "model": "deepseek-chat",   // or "deepseek-reasoner"
            "messages": [
                [
                    "role": "system",
                    "content": systemInstruction
                ],
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "temperature": 0.7,
            "stream": false
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        print("🚀 DeepSeek Request started...")
        print("🌐 URL:", baseURL)
        print("🧠 Model: deepseek-chat")

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw AppError.networkUnavailable
        }

        let raw = String(data: data, encoding: .utf8) ?? "unreadable"

        print("📡 Status Code:", http.statusCode)
        print("📦 Raw Response:\n", raw)

        switch http.statusCode {
        case 200...299:
            break
        case 401, 403:
            throw AppError.unknown("Invalid DeepSeek API key.")
        case 429:
            throw AppError.rateLimitExceeded
        default:
            throw AppError.requestFailed(statusCode: http.statusCode)
        }

        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let choices = json["choices"] as? [[String: Any]],
            let first = choices.first,
            let message = first["message"] as? [String: Any],
            let content = message["content"] as? String,
            !content.isEmpty
        else {
            throw AppError.aiResponseInvalid
        }

        return content
    }
}
