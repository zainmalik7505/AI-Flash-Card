//
//  OCRRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

protocol OCRRepository: Sendable {
    func extractText(from imageData: Data) async throws -> String
    func extractText(from imageDataArray: [Data]) async throws -> [String]
}
