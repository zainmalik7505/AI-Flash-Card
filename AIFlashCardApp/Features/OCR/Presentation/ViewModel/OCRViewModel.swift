//
//  OCRViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import Foundation
import SwiftUI
import PhotosUI

@Observable
final class OCRViewModel {

    // MARK: - State
    enum State: Equatable {
        case idle
        case processing
        case success(String)      // extracted text
        case failure(AppError)
    }

    var state: State = .idle
    var selectedItems: [PhotosPickerItem] = []    // bound to PhotosPicker
    var selectedImages: [UIImage] = []
    var showCamera = false

    // Extracted text — read by the next screen (flashcard generation)
    var extractedText: String {
        if case .success(let text) = state { return text }
        return ""
    }

    var isProcessing: Bool { state == .processing }

    var hasExtractedText: Bool {
        if case .success = state { return true }
        return false
    }

    // MARK: - Dependencies
    private let extractTextUseCase: ExtractTextUseCase

    init(extractTextUseCase: ExtractTextUseCase) {
        self.extractTextUseCase = extractTextUseCase
    }

    // MARK: - Actions

    // Called when PhotosPicker selection changes
    func loadSelectedImages() async {
        var images: [UIImage] = []

        for item in selectedItems {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }

        selectedImages = images

        if !images.isEmpty {
            await processImages(images)
        }
    }

    // Called when camera captures a photo
    func processCamera(image: UIImage) async {
        selectedImages = [image]
        await processImages([image])
    }

    func clearSelection() {
        state = .idle
        selectedItems = []
        selectedImages = []
    }

    // MARK: - Private

    private func processImages(_ images: [UIImage]) async {
        state = .processing

        do {
            let imageDataArray = images.compactMap {
                // WHY JPEG at 0.8 quality instead of PNG?
                // PNG is lossless but 3–5x larger. Vision doesn't need
                // pixel-perfect fidelity — 0.8 JPEG is indistinguishable
                // for OCR purposes and processes faster.
                $0.jpegData(compressionQuality: 0.8)
            }

            guard !imageDataArray.isEmpty else {
                state = .failure(.imageProcessingFailed)
                return
            }

            let text: String
            if imageDataArray.count == 1 {
                text = try await extractTextUseCase.execute(imageData: imageDataArray[0])
            } else {
                text = try await extractTextUseCase.executeMultiple(
                    imageDataArray: imageDataArray
                )
            }

            state = .success(text)

        } catch let error as AppError {
            state = .failure(error)
        } catch {
            state = .failure(.unknown(error.localizedDescription))
        }
    }
}
