//
//  ExtractTextUseCase.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

final class ExtractTextUseCase: Sendable {
    private let ocrRepository: any OCRRepository

    init(ocrRepository: any OCRRepository) {
        self.ocrRepository = ocrRepository
    }

    func execute(imageData: Data) async throws -> String {
        let text = try await ocrRepository.extractText(from: imageData)

        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppError.noTextFound
        }

        return text
    }

    func executeMultiple(imageDataArray: [Data]) async throws -> String {
        let results = try await ocrRepository.extractText(from: imageDataArray)
        // Business rule: join pages with double newline
        return results
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }
}
