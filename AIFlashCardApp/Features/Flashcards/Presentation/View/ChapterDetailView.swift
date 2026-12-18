//
//  ChapterDetailView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct ChapterDetailView: View {
    let chapter: Chapter
    let subject: Subject
    @State private var viewModel: FlashcardViewModel
    @Environment(AppRouter.self) private var router
    private let container: AppContainer

    init(chapter: Chapter, subject: Subject, router: AppRouter, container: AppContainer) {
        self.chapter = chapter
        self.subject = subject
        self.container = container
        _viewModel = State(initialValue: FlashcardViewModel(
            generateUseCase: container.generateFlashcardsUseCase,
            getUseCase: container.getFlashcardsUseCase,
            saveUseCase: container.saveFlashcardsUseCase
        ))
    }

    var body: some View {
        List {
            Section {
                statsHeader
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                actionsRow
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if !viewModel.flashcards.isEmpty {
                Section("Flashcards (\(viewModel.flashcards.count))") {
                    ForEach(viewModel.flashcards) { card in
                        FlashcardRowView(card: card)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { i in
                            viewModel.deleteFlashcard(viewModel.flashcards[i])
                        }
                    }
                }
            } else if !viewModel.isLoading {
                Section {
                    emptyCardsState
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(chapter.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Type Notes") {
                        router.present(.generateFlashcards(subject, chapter, prefillText: ""))
                    }
                    Button("Scan with Camera") {
                        router.present(.ocr)
                    }
                } label: {
                    Label("Generate", systemImage: "sparkles")
                }
            }
        }
        .alert("Error", isPresented: $viewModel.showError, presenting: viewModel.error) { _ in
            Button("OK", role: .cancel) {}
        } message: { e in
            Text(e.errorDescription ?? "")
        }
        .task { await viewModel.loadFlashcards(chapterId: chapter.id) }
    }

    // MARK: - Sections

    private var statsHeader: some View {
        HStack(spacing: DSSpacing.md) {
            statCard(value: "\(viewModel.flashcards.count)", label: "Total",    icon: "square.stack.fill")
            statCard(value: "\(viewModel.dueCount)",         label: "Due",      icon: "clock.fill", isHighlighted: viewModel.dueCount > 0)
            statCard(value: "\(viewModel.flashcards.filter { $0.confidenceLevel == .easy }.count)", label: "Mastered", icon: "checkmark.seal.fill")
        }
    }

    private func statCard(value: String, label: String, icon: String, isHighlighted: Bool = false) -> some View {
        DSCard {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(isHighlighted ? DSColors.warning : DSColors.primary)
                Text(value)
                    .font(DSTypography.title3)
                    .foregroundStyle(DSColors.textPrimary)
                Text(label)
                    .font(DSTypography.caption)
                    .foregroundStyle(DSColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var actionsRow: some View {
        VStack(spacing: DSSpacing.sm) {
            HStack(spacing: DSSpacing.md) {
                DSButton(
                    title: "Study",
                    style: .primary,
                    isDisabled: viewModel.flashcards.isEmpty
                ) {
                    router.presentFullScreen(.studySession(
                        viewModel.flashcards.filter(\.isOverdue)
                    ))
                }
                DSButton(title: "Generate", style: .secondary) {
                    router.present(.generateFlashcards(subject, chapter, prefillText: ""))
                }
            }
            DSButton(
                title: "Take Quiz",
                style: .secondary,
                isDisabled: viewModel.flashcards.count < 3
            ) {
                router.presentFullScreen(.quiz(viewModel.flashcards))
            }
        }
    }

    private var emptyCardsState: some View {
        VStack(spacing: DSSpacing.md) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(DSColors.textSecondary.opacity(0.4))
            Text("No flashcards yet")
                .font(DSTypography.headline)
            Text("Paste your notes or scan a photo to generate flashcards with AI.")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, DSSpacing.xxl)
        .frame(maxWidth: .infinity)
    }
}
