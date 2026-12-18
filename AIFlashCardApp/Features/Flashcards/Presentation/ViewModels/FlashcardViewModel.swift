//
//  FlashcardViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

@Observable
final class FlashcardViewModel {

    // MARK: - State
    var flashcards: [Flashcard] = []
    var isLoading = false
    var isGenerating = false
    var error: AppError?
    var showError = false

    // Generate sheet state
    var showGenerateSheet = false
    var notesText = ""
    var desiredCount = 10

    // MARK: - Dependencies
    private let generateUseCase: GenerateFlashcardsUseCase
    private let getUseCase: GetFlashcardsUseCase
    private let saveUseCase: SaveFlashcardsUseCase

    init(
        generateUseCase: GenerateFlashcardsUseCase,
        getUseCase: GetFlashcardsUseCase,
        saveUseCase: SaveFlashcardsUseCase
    ) {
        self.generateUseCase = generateUseCase
        self.getUseCase = getUseCase
        self.saveUseCase = saveUseCase
    }

    var isGenerateFormValid: Bool {
        notesText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 20
    }

    var dueCount: Int {
        flashcards.filter(\.isOverdue).count
    }

    // MARK: - Actions
    func loadFlashcards(chapterId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            flashcards = try await getUseCase.execute(chapterId: chapterId)
        } catch let e as AppError {
            error = e; showError = true
        } catch {
            self.error = .unknown(error.localizedDescription); showError = true
        }
    }

    func generateFlashcards(
        subjectId: String,
        chapterId: String,
        subjectName: String
    ) async {
        isGenerating = true
        defer { isGenerating = false }
        do {
            let generated = try await generateUseCase.execute(
                text: notesText,
                subject: subjectName,
                chapterId: chapterId,
                subjectId: subjectId,
                count: desiredCount
            )
            flashcards.append(contentsOf: generated)
            notesText = ""
            showGenerateSheet = false
        } catch let e as AppError {
            error = e; showError = true
        } catch {
            self.error = .unknown(error.localizedDescription); showError = true
        }
    }

    func deleteFlashcard(_ flashcard: Flashcard) {
        flashcards.removeAll { $0.id == flashcard.id }
    }
}
