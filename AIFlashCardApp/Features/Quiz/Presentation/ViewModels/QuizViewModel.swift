//
//  QuizViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation

@Observable
final class QuizViewModel {

    // MARK: - State
    enum QuizState {
        case loading
        case ready(Quiz)
        case answering(Quiz, currentIndex: Int)
        case completed(Quiz, answers: [String: String])
        case failed(AppError)
    }

    var quizState: QuizState = .loading
    var selectedAnswer: String? = nil
    var showAnswer: Bool = false

    // MARK: - Dependencies
    private let generateQuizUseCase: GenerateQuizUseCase
    private let submitQuizUseCase: SubmitQuizUseCase

    init(
        generateQuizUseCase: GenerateQuizUseCase,
        submitQuizUseCase: SubmitQuizUseCase
    ) {
        self.generateQuizUseCase = generateQuizUseCase
        self.submitQuizUseCase = submitQuizUseCase
    }

    // MARK: - Computed

    var currentQuestion: Question? {
        guard case .answering(let quiz, let index) = quizState else { return nil }
        guard index < quiz.questions.count else { return nil }
        return quiz.questions[index]
    }

    var currentIndex: Int {
        guard case .answering(_, let index) = quizState else { return 0 }
        return index
    }

    var totalQuestions: Int {
        guard case .answering(let quiz, _) = quizState else { return 0 }
        return quiz.questions.count
    }

    var progress: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(currentIndex) / Double(totalQuestions)
    }

    // MARK: - Actions

    func generateQuiz(from flashcards: [Flashcard], questionCount: Int = 5) async {
        quizState = .loading

        do {
            let quiz = try await generateQuizUseCase.execute(
                flashcards: flashcards,
                questionCount: questionCount
            )
            quizState = .answering(quiz, currentIndex: 0)
        } catch let e as AppError {
            quizState = .failed(e)
        } catch {
            quizState = .failed(.unknown(error.localizedDescription))
        }
    }

    func selectAnswer(_ answer: String) {
        guard selectedAnswer == nil else { return } // prevent double tap
        selectedAnswer = answer
        withVisualDelay {
            self.showAnswer = true
        }
    }

    func nextQuestion() {
        guard case .answering(let quiz, let index) = quizState else { return }

        // Record answer
        var answers: [String: String] = [:]
        if case .answering = quizState,
           let question = currentQuestion,
           let selected = selectedAnswer {
            answers[question.id] = selected
        }

        let nextIndex = index + 1

        if nextIndex >= quiz.questions.count {
            // Build full answers map from accumulated state
            quizState = .completed(quiz, answers: buildAnswers(quiz: quiz))
            Task { await saveResults(quiz: quiz) }
        } else {
            selectedAnswer = nil
            showAnswer = false
            quizState = .answering(quiz, currentIndex: nextIndex)
        }
    }

    // MARK: - Private

    // WHY track answers separately?
    // QuizState.answering only knows the current question.
    // We need all answers at completion to show the results screen.
    // This accumulator builds the full map.
    private var answersAccumulator: [String: String] = [:]

    func selectAndRecord(_ answer: String) {
        guard selectedAnswer == nil else { return }
        selectedAnswer = answer
        if let question = currentQuestion {
            answersAccumulator[question.id] = answer
        }
        withVisualDelay {
            self.showAnswer = true
        }
    }

    func advance() {
        guard case .answering(let quiz, let index) = quizState else { return }

        let nextIndex = index + 1

        if nextIndex >= quiz.questions.count {
            quizState = .completed(quiz, answers: answersAccumulator)
            Task { await saveResults(quiz: quiz) }
        } else {
            selectedAnswer = nil
            showAnswer = false
            quizState = .answering(quiz, currentIndex: nextIndex)
        }
    }

    private func buildAnswers(quiz: Quiz) -> [String: String] {
        answersAccumulator
    }

    private func saveResults(quiz: Quiz) async {
        let attempt = QuizAttempt(
            id: UUID().uuidString,
            quizId: quiz.id,
            answers: answersAccumulator,
            scorePercentage: calculateScore(quiz: quiz, answers: answersAccumulator),
            completedAt: Date()
        )
        try? await submitQuizUseCase.execute(attempt: attempt, quizId: quiz.id)
    }

    private func calculateScore(quiz: Quiz, answers: [String: String]) -> Double {
        guard !quiz.questions.isEmpty else { return 0 }
        let correct = quiz.questions.filter { answers[$0.id] == $0.correctAnswer }.count
        return Double(correct) / Double(quiz.questions.count) * 100
    }

    // WHY withVisualDelay?
    // After tapping an answer, we briefly show the correct/wrong
    // state before enabling the Next button. Pure UX polish —
    // gives the user a moment to register the feedback.
    private func withVisualDelay(_ action: @escaping () -> Void) {
        Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 0.3s
            await MainActor.run { action() }
        }
    }
}
