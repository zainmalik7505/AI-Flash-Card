//
//  QuizView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import SwiftUI

struct QuizView: View {
    @State private var viewModel: QuizViewModel
    @Environment(\.dismiss) private var dismiss
    let flashcards: [Flashcard]

    init(flashcards: [Flashcard], router: AppRouter, container: AppContainer) {
        self.flashcards = flashcards
        _viewModel = State(initialValue: QuizViewModel(
            generateQuizUseCase: container.generateQuizUseCase,
            submitQuizUseCase: container.submitQuizUseCase
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.quizState {
                case .loading:
                    quizLoadingView

                case .answering:
                    questionView

                case .completed(let quiz, let answers):
                    QuizResultsView(
                        quiz: quiz,
                        answers: answers,
                        onDismiss: { dismiss() }
                    )

                case .failed(let error):
                    quizErrorView(error: error)

                case .ready:
                    EmptyView()
                }
            }
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Exit") { dismiss() }
                        .foregroundStyle(DSColors.textSecondary)
                }
            }
        }
        .task {
            await viewModel.generateQuiz(from: flashcards)
        }
    }

    // MARK: - Loading

    private var quizLoadingView: some View {
        VStack(spacing: DSSpacing.lg) {
            ProgressView()
                .scaleEffect(1.3)
            Text("Generating quiz...")
                .font(DSTypography.callout)
                .foregroundStyle(DSColors.textSecondary)
            Text("AI is creating questions from your flashcards")
                .font(DSTypography.caption)
                .foregroundStyle(DSColors.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Question

    private var questionView: some View {
        VStack(spacing: 0) {
            // Progress bar
            progressHeader
                .padding(.horizontal, DSSpacing.lg)
                .padding(.top, DSSpacing.md)

            ScrollView {
                VStack(spacing: DSSpacing.xl) {
                    if let question = viewModel.currentQuestion {
                        questionCard(question: question)
                        answersGrid(question: question)

                        if viewModel.showAnswer {
                            nextButton
                        }
                    }
                }
                .padding(.horizontal, DSSpacing.lg)
                .padding(.top, DSSpacing.lg)
                .padding(.bottom, DSSpacing.xxxl)
            }
        }
    }

    private var progressHeader: some View {
        VStack(spacing: DSSpacing.xs) {
            HStack {
                Text("Question \(viewModel.currentIndex + 1) of \(viewModel.totalQuestions)")
                    .font(DSTypography.caption.weight(.medium))
                    .foregroundStyle(DSColors.textSecondary)
                Spacer()
            }
            ProgressView(value: viewModel.progress)
                .tint(DSColors.primary)
        }
    }

    private func questionCard(question: Question) -> some View {
        DSCard {
            VStack(spacing: DSSpacing.sm) {
                HStack {
                    Image(systemName: "questionmark.circle.fill")
                        .foregroundStyle(DSColors.primary)
                    Text("Question")
                        .font(DSTypography.caption.weight(.semibold))
                        .foregroundStyle(DSColors.primary)
                    Spacer()
                }
                Text(question.text)
                    .font(DSTypography.title3)
                    .foregroundStyle(DSColors.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(DSSpacing.sm)
        }
    }

    private func answersGrid(question: Question) -> some View {
        VStack(spacing: DSSpacing.sm) {
            ForEach(question.options, id: \.self) { option in
                answerButton(option: option, question: question)
            }
        }
    }

    private func answerButton(option: String, question: Question) -> some View {
        let isSelected = viewModel.selectedAnswer == option
        let isCorrect = option == question.correctAnswer
        let showFeedback = viewModel.showAnswer

        return Button {
            viewModel.selectAndRecord(option)
        } label: {
            HStack(spacing: DSSpacing.md) {
                // Answer indicator circle
                ZStack {
                    Circle()
                        .stroke(indicatorBorderColor(
                            isSelected: isSelected,
                            isCorrect: isCorrect,
                            showFeedback: showFeedback
                        ), lineWidth: 1.5)
                        .frame(width: 24, height: 24)

                    if showFeedback && isCorrect {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(DSColors.success)
                    } else if showFeedback && isSelected && !isCorrect {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(DSColors.error)
                    } else if isSelected {
                        Circle()
                            .fill(DSColors.primary)
                            .frame(width: 12, height: 12)
                    }
                }

                Text(option)
                    .font(DSTypography.body)
                    .foregroundStyle(answerTextColor(
                        isSelected: isSelected,
                        isCorrect: isCorrect,
                        showFeedback: showFeedback
                    ))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(DSSpacing.md)
            .background(answerBackground(
                isSelected: isSelected,
                isCorrect: isCorrect,
                showFeedback: showFeedback
            ))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(indicatorBorderColor(
                        isSelected: isSelected,
                        isCorrect: isCorrect,
                        showFeedback: showFeedback
                    ), lineWidth: 1)
            )
        }
        .disabled(viewModel.showAnswer)
        .animation(.easeInOut(duration: 0.2), value: viewModel.showAnswer)
    }

    private var nextButton: some View {
        VStack(spacing: DSSpacing.sm) {
            // Explanation if available
            if let question = viewModel.currentQuestion,
               let explanation = question.explanation {
                DSCard {
                    HStack(alignment: .top, spacing: DSSpacing.sm) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundStyle(DSColors.warning)
                        Text(explanation)
                            .font(DSTypography.body)
                            .foregroundStyle(DSColors.textSecondary)
                    }
                }
            }

            DSButton(
                title: viewModel.currentIndex + 1 == viewModel.totalQuestions
                    ? "See Results"
                    : "Next Question",
                style: .primary
            ) {
                withAnimation(.easeInOut(duration: 0.25)) {
                    viewModel.advance()
                }
            }
        }
    }

    // MARK: - Error

    private func quizErrorView(error: AppError) -> some View {
        VStack(spacing: DSSpacing.lg) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(DSColors.warning)
            Text("Couldn't generate quiz")
                .font(DSTypography.title3)
                .foregroundStyle(DSColors.textPrimary)
            Text(error.errorDescription ?? "An error occurred.")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DSSpacing.xl)
            DSButton(title: "Try Again", style: .primary) {
                Task { await viewModel.generateQuiz(from: flashcards) }
            }
            .padding(.horizontal, DSSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Color helpers

    private func indicatorBorderColor(isSelected: Bool, isCorrect: Bool, showFeedback: Bool) -> Color {
        if showFeedback {
            if isCorrect { return DSColors.success }
            if isSelected { return DSColors.error }
        }
        return isSelected ? DSColors.primary : DSColors.divider
    }

    private func answerTextColor(isSelected: Bool, isCorrect: Bool, showFeedback: Bool) -> Color {
        if showFeedback {
            if isCorrect { return DSColors.success }
            if isSelected && !isCorrect { return DSColors.error }
        }
        return DSColors.textPrimary
    }

    private func answerBackground(isSelected: Bool, isCorrect: Bool, showFeedback: Bool) -> Color {
        if showFeedback {
            if isCorrect { return DSColors.success.opacity(0.08) }
            if isSelected && !isCorrect { return DSColors.error.opacity(0.08) }
        }
        return isSelected ? DSColors.primaryLight : DSColors.surfaceCard
    }
}
