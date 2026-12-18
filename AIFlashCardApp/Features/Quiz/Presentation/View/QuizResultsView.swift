//
//  QuizResultsView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct QuizResultsView: View {
    let quiz: Quiz
    let answers: [String: String]
    let onDismiss: () -> Void

    private var correctCount: Int {
        quiz.questions.filter { answers[$0.id] == $0.correctAnswer }.count
    }

    private var scorePercentage: Double {
        guard !quiz.questions.isEmpty else { return 0 }
        return Double(correctCount) / Double(quiz.questions.count) * 100
    }

    var body: some View {
        ScrollView {
            VStack(spacing: DSSpacing.xl) {
                scoreHeader
                statsRow
                answerReview
                DSButton(title: "Done", style: .primary, action: onDismiss)
                    .padding(.bottom, DSSpacing.xl)
            }
            .padding(.horizontal, DSSpacing.lg)
            .padding(.top, DSSpacing.lg)
        }
    }

    // MARK: - Score header

    private var scoreHeader: some View {
        VStack(spacing: DSSpacing.md) {
            ZStack {
                Circle()
                    .stroke(DSColors.divider, lineWidth: 8)
                    .frame(width: 120, height: 120)
                Circle()
                    .trim(from: 0, to: scorePercentage / 100)
                    .stroke(scoreColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: scorePercentage)
                VStack(spacing: 2) {
                    Text("\(Int(scorePercentage))%")
                        .font(DSTypography.title.weight(.bold))
                        .foregroundStyle(scoreColor)
                    Text("Score")
                        .font(DSTypography.caption)
                        .foregroundStyle(DSColors.textSecondary)
                }
            }

            Text(scoreTitle)
                .font(DSTypography.title3)
                .foregroundStyle(DSColors.textPrimary)

            Text(quiz.title)
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
        }
    }

    private var statsRow: some View {
        HStack(spacing: DSSpacing.md) {
            statCard(
                value: "\(correctCount)",
                label: "Correct",
                icon: "checkmark.circle.fill",
                color: DSColors.success
            )
            statCard(
                value: "\(quiz.questions.count - correctCount)",
                label: "Wrong",
                icon: "xmark.circle.fill",
                color: DSColors.error
            )
            statCard(
                value: "\(quiz.questions.count)",
                label: "Total",
                icon: "list.bullet.circle.fill",
                color: DSColors.primary
            )
        }
    }

    private func statCard(value: String, label: String, icon: String, color: Color) -> some View {
        DSCard {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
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

    // MARK: - Answer review

    private var answerReview: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            Text("Review")
                .font(DSTypography.headline)
                .foregroundStyle(DSColors.textPrimary)

            ForEach(Array(quiz.questions.enumerated()), id: \.element.id) { index, question in
                reviewCard(index: index + 1, question: question)
            }
        }
    }

    private func reviewCard(index: Int, question: Question) -> some View {
        let userAnswer = answers[question.id]
        let isCorrect = userAnswer == question.correctAnswer

        return DSCard {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                // Question header
                HStack(alignment: .top) {
                    Text("Q\(index)")
                        .font(DSTypography.caption.weight(.bold))
                        .foregroundStyle(DSColors.textSecondary)
                        .frame(width: 28)
                    Text(question.text)
                        .font(DSTypography.body.weight(.medium))
                        .foregroundStyle(DSColors.textPrimary)
                    Spacer()
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(isCorrect ? DSColors.success : DSColors.error)
                }

                Divider()

                // Your answer
                if let userAnswer {
                    answerRow(
                        label: "Your answer",
                        value: userAnswer,
                        color: isCorrect ? DSColors.success : DSColors.error
                    )
                }

                // Correct answer (only show if wrong)
                if !isCorrect {
                    answerRow(
                        label: "Correct answer",
                        value: question.correctAnswer,
                        color: DSColors.success
                    )
                }

                // Explanation
                if let explanation = question.explanation {
                    HStack(alignment: .top, spacing: DSSpacing.xs) {
                        Image(systemName: "lightbulb.fill")
                            .font(.caption)
                            .foregroundStyle(DSColors.warning)
                        Text(explanation)
                            .font(DSTypography.caption)
                            .foregroundStyle(DSColors.textSecondary)
                    }
                    .padding(.top, 2)
                }
            }
        }
    }

    private func answerRow(label: String, value: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: DSSpacing.xs) {
            Text(label + ":")
                .font(DSTypography.caption.weight(.semibold))
                .foregroundStyle(DSColors.textSecondary)
                .frame(width: 90, alignment: .leading)
            Text(value)
                .font(DSTypography.caption)
                .foregroundStyle(color)
        }
    }

    // MARK: - Helpers

    private var scoreColor: Color {
        if scorePercentage >= 80 { return DSColors.success }
        if scorePercentage >= 50 { return DSColors.warning }
        return DSColors.error
    }

    private var scoreTitle: String {
        if scorePercentage >= 80 { return "Excellent work! 🎉" }
        if scorePercentage >= 60 { return "Good effort! 👍" }
        if scorePercentage >= 40 { return "Keep practicing! 📚" }
        return "Review your notes and try again 💪"
    }
}
