//
//  StudySessionView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import SwiftUI

struct StudySessionView: View {
    @State private var viewModel: StudySessionViewModel
    @Environment(\.dismiss) private var dismiss

    init(cards: [Flashcard], router: AppRouter, container: AppContainer) {
        _viewModel = State(initialValue: StudySessionViewModel(
            cards: cards,
            saveUseCase: container.saveFlashcardsUseCase,
            authRepository: container.authRepository,
            flashcardRepository: container.flashcardRepository
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.sessionState {
                case .studying:
                    studyView
                case .completed:
                    StudyResultsView(viewModel: viewModel) {
                        dismiss()
                    }
                }
            }
            .navigationTitle("Study Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("End") { dismiss() }
                        .foregroundStyle(DSColors.textSecondary)
                }
            }
        }
    }

    private var studyView: some View {
        VStack(spacing: DSSpacing.xl) {
            progressSection
            Spacer()

            if let card = viewModel.currentCard {
                flashCardView(card: card)
            }

            Spacer()

            if viewModel.isFlipped {
                ratingButtons
            } else {
                tapHintText
            }
        }
        .padding(.horizontal, DSSpacing.lg)
        .padding(.bottom, DSSpacing.xl)
        .animation(.easeInOut(duration: 0.3), value: viewModel.currentIndex)
        .animation(.easeInOut(duration: 0.3), value: viewModel.sessionState == .completed)
    }

    private var progressSection: some View {
        VStack(spacing: DSSpacing.xs) {
            HStack {
                Text("\(viewModel.currentIndex + 1) of \(viewModel.sessionCards.count)")
                    .font(DSTypography.caption)
                    .foregroundStyle(DSColors.textSecondary)
                Spacer()
                Text("\(viewModel.remainingCount) remaining")
                    .font(DSTypography.caption)
                    .foregroundStyle(DSColors.textSecondary)
            }
            ProgressView(value: viewModel.progress)
                .tint(DSColors.primary)
        }
    }

    private func flashCardView(card: Flashcard) -> some View {
        ZStack {
            // Front
            DSCard {
                VStack {
                    Text("Question")
                        .font(DSTypography.caption.weight(.semibold))
                        .foregroundStyle(DSColors.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Spacer()
                    Text(card.front)
                        .font(DSTypography.title3)
                        .foregroundStyle(DSColors.textPrimary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                    Spacer()
                }
                .padding(DSSpacing.md)
                .frame(minHeight: 240)
            }
            .opacity(viewModel.isFlipped ? 0 : 1)
            .rotation3DEffect(.degrees(viewModel.isFlipped ? 180 : 0), axis: (0, 1, 0))

            // Back
            DSCard {
                VStack {
                    Text("Answer")
                        .font(DSTypography.caption.weight(.semibold))
                        .foregroundStyle(DSColors.success)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Spacer()
                    Text(card.back)
                        .font(DSTypography.title3)
                        .foregroundStyle(DSColors.textPrimary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                    Spacer()
                }
                .padding(DSSpacing.md)
                .frame(minHeight: 240)
            }
            .opacity(viewModel.isFlipped ? 1 : 0)
            .rotation3DEffect(.degrees(viewModel.isFlipped ? 0 : -180), axis: (0, 1, 0))
        }
        .onTapGesture {
            withAnimation(.spring(duration: 0.5)) {
                viewModel.flip()
            }
        }
        // Remove .animation modifier — withAnimation on the gesture handles it
    }

    private var tapHintText: some View {
        Text("Tap card to reveal answer")
            .font(DSTypography.callout)
            .foregroundStyle(DSColors.textSecondary)
            .padding(.bottom, DSSpacing.md)
    }

    private var ratingButtons: some View {
        VStack(spacing: DSSpacing.sm) {
            Text("How well did you know this?")
                .font(DSTypography.callout)
                .foregroundStyle(DSColors.textSecondary)

            HStack(spacing: DSSpacing.sm) {
                ratingButton("Hard",   color: DSColors.error,   confidence: .hard)
                ratingButton("Medium", color: DSColors.warning, confidence: .medium)
                ratingButton("Easy",   color: DSColors.success, confidence: .easy)
            }
        }
        .onChange(of: viewModel.currentIndex) {
            withAnimation(.easeInOut(duration: 0.3)) { }
        }
    }

    private func ratingButton(_ title: String, color: Color, confidence: ConfidenceLevel) -> some View {
        Button {
            Task { await viewModel.rate(confidence) }
        } label: {
            Text(title)
                .font(DSTypography.headline)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DSSpacing.md)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
