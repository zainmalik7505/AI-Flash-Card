//
//  OCRRepositoryImpl.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

final class VisionOCRRepository: OCRRepository {

    private let service: VisionOCRService

    init(service: VisionOCRService = VisionOCRService()) {
        self.service = service
    }

    // MARK: - Single image
    func extractText(from imageData: Data) async throws -> String {
        try await service.extractText(from: imageData)
    }

    // MARK: - Multiple images (multi-page notes)
    // WHY process concurrently with TaskGroup?
    // If a user uploads 5 photos of their notes, processing them
    // sequentially takes 5x as long. TaskGroup runs all extractions
    // in parallel and preserves the original order.
    func extractText(from imageDataArray: [Data]) async throws -> [String] {
        try await withThrowingTaskGroup(of: (Int, String).self) { group in

            for (index, data) in imageDataArray.enumerated() {
                group.addTask {
                    let text = try await self.service.extractText(from: data)
                    return (index, text)   // carry index to restore order
                }
            }

            // Collect results — they arrive in completion order, not submission order
            var results: [(Int, String)] = []
            for try await result in group {
                results.append(result)
            }

            // Sort by original index to restore page order
            return results
                .sorted { $0.0 < $1.0 }
                .map { $0.1 }
        }
    }
}
