//
//  OpenRouterProvider.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

// Infrastructure/AI/Providers/OpenRouterProvider.swift

import Foundation

final class OpenRouterProvider: AIProvider {

    private let apiKey: String
    private let session: URLSession
    private let baseURL = "https://openrouter.ai/api/v1/chat/completions"
    private let model = "google/gemini-2.5-flash-lite"

    init(apiKey: String? = nil, session: URLSession = .shared) {
        self.apiKey = apiKey ?? APIKeys.openRouter
        self.session = session
    }

    func generate(prompt: String, systemInstruction: String) async throws -> String {
        let request = try buildRequest(prompt: prompt, system: systemInstruction)

        print("🚀 OpenRouter Request started...")
        print("🌐 URL: \(baseURL)")
        print("🧠 Model: \(model)")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.networkUnavailable
        }

        print("📡 Status Code: \(httpResponse.statusCode)")
        print("📦 Raw Response:\n \(String(data: data, encoding: .utf8) ?? "unreadable")")

        try validateStatusCode(httpResponse.statusCode)

        let dto = try decode(OpenRouterResponseDTO.self, from: data)

        guard let content = dto.firstContent, !content.isEmpty else {
            throw AppError.aiResponseInvalid
        }

        // WHY strip markdown fences?
        // OpenRouter models often wrap JSON in ```json ... ```
        // even when instructed not to. AIRepositoryImpl expects
        // raw JSON — strip the fences before returning.
        return stripMarkdownFences(from: content)
    }

    // MARK: - Private

    private func buildRequest(prompt: String, system: String) throws -> URLRequest {
        guard let url = URL(string: baseURL) else {
            throw AppError.unknown("Invalid OpenRouter URL")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("AIFlashcardApp", forHTTPHeaderField: "X-Title")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user",   "content": prompt]
            ],
            "temperature": 0.7,
            "max_tokens": 2048
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    private func validateStatusCode(_ code: Int) throws {
        switch code {
        case 200...299: return
        case 429:       throw AppError.rateLimitExceeded
        case 401, 403:  throw AppError.unknown("Invalid OpenRouter API key.")
        case 400:       throw AppError.aiResponseInvalid
        case 500...599: throw AppError.aiProviderUnavailable
        default:        throw AppError.requestFailed(statusCode: code)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw AppError.decodingFailed(error.localizedDescription)
        }
    }

    // WHY a dedicated fence stripper?
    // Models return ```json\n{...}\n``` or ``` {...} ```.
    // A simple trim handles both patterns without regex.
    private func stripMarkdownFences(from text: String) -> String {
        var result = text.trimmingCharacters(in: .whitespacesAndNewlines)

        if result.hasPrefix("```json") {
            result = String(result.dropFirst(7))
        } else if result.hasPrefix("```") {
            result = String(result.dropFirst(3))
        }

        if result.hasSuffix("```") {
            result = String(result.dropLast(3))
        }

        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
