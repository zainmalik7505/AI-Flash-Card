//
//  VisionOCRService.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation
import Vision
import UIKit

// WHY a separate VisionOCRService instead of putting Vision
// calls directly in VisionOCRRepository?
//
// VisionOCRService answers: "how do I extract text from an image
// using Apple's Vision framework?"
//
// VisionOCRRepository answers: "how do I fulfill the OCRRepository
// contract using any underlying OCR engine?"
//
// This split means you could swap Vision for a third-party OCR
// (Google ML Kit, Tesseract) by replacing only VisionOCRService —
// VisionOCRRepository and everything above it stays unchanged.

final class VisionOCRService: Sendable {

    // MARK: - Extract text from single image data

    func extractText(from imageData: Data) async throws -> String {
        guard let uiImage = UIImage(data: imageData) else {
            throw AppError.imageProcessingFailed
        }

        // Normalize orientation before sending to Vision.
        // WHY? Photos taken in portrait mode have an orientation
        // flag that Vision can misread, producing garbled output.
        guard let cgImage = normalizedCGImage(from: uiImage) else {
            throw AppError.imageProcessingFailed
        }

        return try await recognizeText(in: cgImage)
    }

    // MARK: - Core Vision request

    private func recognizeText(in cgImage: CGImage) async throws -> String {
        // WHY withCheckedThrowingContinuation?
        // VNRecognizeTextRequest uses a completion handler callback —
        // old Apple API style. This bridge converts it to async/await
        // so callers never see the callback pattern.
        try await withCheckedThrowingContinuation { continuation in

            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: AppError.imageProcessingFailed)
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation],
                      !observations.isEmpty else {
                    continuation.resume(throwing: AppError.noTextFound)
                    return
                }

                let text = self.assembleText(from: observations)

                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    continuation.resume(throwing: AppError.noTextFound)
                } else {
                    continuation.resume(returning: text)
                }
            }

            // WHY .accurate instead of .fast?
            // .fast is fine for real-time scanning.
            // .accurate is better for study notes — more OCR passes,
            // handles handwriting better, worth the extra 200ms.
            request.recognitionLevel = .accurate

            // WHY true for usesLanguageCorrection?
            // Vision uses a language model to fix "Th1s" → "This".
            // Essential for handwritten notes where characters blur.
            request.usesLanguageCorrection = true

            // Limit to languages your app supports
            request.recognitionLanguages = ["en-US"]

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: AppError.imageProcessingFailed)
            }
        }
    }

    // MARK: - Text assembly

    // WHY not just join all strings with spaces?
    // Vision returns one observation per text line. Joining with
    // spaces loses paragraph structure. Joining with newlines
    // preserves the document layout — better for AI prompts.
    private func assembleText(from observations: [VNRecognizedTextObservation]) -> String {
        observations
            .compactMap { observation in
                // topCandidates(1) returns the most likely reading.
                // confidence threshold of 0.3 filters out noise
                // without being too aggressive.
                guard let candidate = observation.topCandidates(1).first,
                      candidate.confidence > 0.3 else { return nil }
                return candidate.string
            }
            .joined(separator: "\n")
    }

    // MARK: - Image normalization

    // WHY normalize orientation?
    // UIImage tracks orientation as metadata — the pixel data
    // itself is always stored in a fixed orientation.
    // CGImage (what Vision uses) ignores UIImage's orientation flag.
    // Without normalization, a photo taken in portrait becomes
    // landscape when Vision sees it → columns become rows → garbage output.
    private func normalizedCGImage(from image: UIImage) -> CGImage? {
        guard image.imageOrientation != .up else {
            // Already correct orientation — just use cgImage directly
            return image.cgImage
        }

        // Redraw with correct orientation baked into pixel data
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        defer { UIGraphicsEndImageContext() }
        image.draw(in: CGRect(origin: .zero, size: image.size))
        return UIGraphicsGetImageFromCurrentImageContext()?.cgImage
    }
}
