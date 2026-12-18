//
//  GeminiProvider.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class GeminiProvider: AIProvider {

    private let apiKey: String
    private let session: URLSession
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models"
    private let model = "gemini-2.0-flash"

    init(apiKey: String? = nil, session: URLSession = .shared) {
        self.apiKey = apiKey ?? APIKeys.gemini
        self.session = session
    }

    func generate(prompt: String, systemInstruction: String) async throws -> String {
        let url = try buildURL()
        let request = try buildRequest(url: url, prompt: prompt, system: systemInstruction)

        // DEBUG — remove before shipping
        print("🌐 Gemini URL: \(url.absoluteString)")
        print("🔑 API Key prefix: \(String(apiKey.prefix(8)))...")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.networkUnavailable
        }

        // DEBUG — print full response
        print("📡 Status code: \(httpResponse.statusCode)")
        print("📦 Raw response: \(String(data: data, encoding: .utf8) ?? "unreadable")")

        try validateStatusCode(httpResponse.statusCode)

        let geminiResponse = try decode(GeminiResponseDTO.self, from: data)

        guard let text = geminiResponse.firstText, !text.isEmpty else {
            throw AppError.aiResponseInvalid
        }

        return text
    }

    // MARK: - Private helpers

    private func buildURL() throws -> URL {
        let urlString = "\(baseURL)/\(model):generateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw AppError.unknown("Invalid Gemini URL")
        }
        return url
    }

    private func buildRequest(url: URL, prompt: String, system: String) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body = GeminiRequestDTO(
            contents: [
                .init(role: "user", parts: [.init(text: prompt)])
            ],
            systemInstruction: .init(parts: [.init(text: system)]),
            generationConfig: .init(
                temperature: 0.7,
                maxOutputTokens: 2048,
                responseMimeType: "application/json"
            )
        )

        request.httpBody = try JSONEncoder().encode(body)
        return request
    }

    private func validateStatusCode(_ code: Int) throws {
        switch code {
        case 200...299: return
        case 429:       throw AppError.rateLimitExceeded
        case 400:       throw AppError.aiResponseInvalid
        case 401, 403:  throw AppError.unknown("Invalid Gemini API key.")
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
}
