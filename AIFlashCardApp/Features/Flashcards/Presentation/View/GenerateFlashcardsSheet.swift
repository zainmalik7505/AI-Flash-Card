//
//  GenerateFlashcardsSheet.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct GenerateFlashcardsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: FlashcardViewModel
    private let subject: Subject
    private let chapter: Chapter

    init(router: AppRouter, subject: Subject, chapter: Chapter, prefillText: String, container: AppContainer) {
        self.subject = subject
        self.chapter = chapter
        _viewModel = State(initialValue: FlashcardViewModel(
            generateUseCase: container.generateFlashcardsUseCase,
            getUseCase: container.getFlashcardsUseCase,
            saveUseCase: container.saveFlashcardsUseCase
        ))
        // Prefill if coming from OCR
        if !prefillText.isEmpty {
            _viewModel = State(initialValue: {
                let vm = FlashcardViewModel(
                    generateUseCase: container.generateFlashcardsUseCase,
                    getUseCase: container.getFlashcardsUseCase,
                    saveUseCase: container.saveFlashcardsUseCase
                )
                vm.notesText = prefillText
                return vm
            }())
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Paste your study notes below. AI will generate flashcards based on the key concepts.")
                        .font(DSTypography.body)
                        .foregroundStyle(DSColors.textSecondary)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                Section("Notes") {
                    TextEditor(text: $viewModel.notesText)
                        .frame(minHeight: 180)
                        .font(DSTypography.body)
                }
                Section("Number of Flashcards") {
                    Stepper("\(viewModel.desiredCount) cards", value: $viewModel.desiredCount, in: 5...20)
                }
            }
            .navigationTitle("Generate Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Generate") {
                        Task {
                            await viewModel.generateFlashcards(
                                subjectId: subject.id,
                                chapterId: chapter.id,
                                subjectName: subject.name
                            )
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.isGenerateFormValid || viewModel.isGenerating)
                    .fontWeight(.semibold)
                }
            }
            .overlay {
                if viewModel.isGenerating {
                    ZStack {
                        Color.black.opacity(0.3).ignoresSafeArea()
                        DSCard {
                            VStack(spacing: DSSpacing.md) {
                                ProgressView().scaleEffect(1.2)
                                Text("Generating flashcards...")
                                    .font(DSTypography.callout)
                                    .foregroundStyle(DSColors.textSecondary)
                            }
                            .padding(DSSpacing.lg)
                        }
                        .padding(.horizontal, 60)
                    }
                }
            }
        }
    }
}
