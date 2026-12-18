//
//  StudyResultsView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct StudyResultsView: View {
    let viewModel: StudySessionViewModel
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: DSSpacing.xl) {
            Spacer()

            // Trophy icon
            Image(systemName: accuracyIcon)
                .font(.system(size: 64))
                .foregroundStyle(DSColors.primary)

            Text(accuracyTitle)
                .font(DSTypography.title)
                .foregroundStyle(DSColors.textPrimary)

            // Stats grid
            HStack(spacing: DSSpacing.md) {
                resultStat(
                    value: "\(viewModel.results.count)",
                    label: "Cards Reviewed",
                    icon: "square.stack.fill"
                )
                resultStat(
                    value: "\(viewModel.correctCount)",
                    label: "Correct",
                    icon: "checkmark.circle.fill",
                    color: DSColors.success
                )
                resultStat(
                    value: formattedDuration,
                    label: "Time",
                    icon: "clock.fill"
                )
            }
            .padding(.horizontal, DSSpacing.lg)

            // Confidence breakdown
            confidenceBreakdown

            Spacer()

            DSButton(title: "Done", style: .primary, action: onDismiss)
                .padding(.horizontal, DSSpacing.lg)
                .padding(.bottom, DSSpacing.xl)
        }
    }

    private var accuracyIcon: String {
        let accuracy = Double(viewModel.correctCount) / Double(max(viewModel.results.count, 1))
        if accuracy >= 0.8 { return "trophy.fill" }
        if accuracy >= 0.5 { return "star.fill" }
        return "arrow.clockwise"
    }

    private var accuracyTitle: String {
        let accuracy = Double(viewModel.correctCount) / Double(max(viewModel.results.count, 1))
        if accuracy >= 0.8 { return "Great session!" }
        if accuracy >= 0.5 { return "Good progress!" }
        return "Keep practicing!"
    }

    private var formattedDuration: String {
        let mins = Int(viewModel.sessionDuration) / 60
        let secs = Int(viewModel.sessionDuration) % 60
        return mins > 0 ? "\(mins)m \(secs)s" : "\(secs)s"
    }

    private func resultStat(value: String, label: String, icon: String, color: Color = DSColors.primary) -> some View {
        DSCard {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(color)
                Text(value)
                    .font(DSTypography.title3)
                    .foregroundStyle(DSColors.textPrimary)
                Text(label)
                    .font(DSTypography.caption)
                    .foregroundStyle(DSColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var confidenceBreakdown: some View {
        let hard   = viewModel.results.filter { $0.confidence == .hard }.count
        let medium = viewModel.results.filter { $0.confidence == .medium }.count
        let easy   = viewModel.results.filter { $0.confidence == .easy }.count

        return DSCard {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                Text("Breakdown")
                    .font(DSTypography.headline)
                    .foregroundStyle(DSColors.textPrimary)
                confidenceRow("Hard",   count: hard,   color: DSColors.error)
                confidenceRow("Medium", count: medium, color: DSColors.warning)
                confidenceRow("Easy",   count: easy,   color: DSColors.success)
            }
        }
        .padding(.horizontal, DSSpacing.lg)
    }

    private func confidenceRow(_ label: String, count: Int, color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textPrimary)
            Spacer()
            Text("\(count) cards")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
        }
    }
}
